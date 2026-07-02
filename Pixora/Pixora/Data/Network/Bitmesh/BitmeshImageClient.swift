import UIKit
import os

enum ImageGenerationError: LocalizedError, Equatable {
    case missingCredentials
    case invalidCredentials
    case networkError(String)
    case httpError(status: Int, message: String)
    case invalidResponse
    case emptyResult
    case decodingFailed
    case rateLimited

    var errorDescription: String? {
        switch self {
        case .missingCredentials:
            return "Bitmesh credentials are not configured"
        case .invalidCredentials:
            return "Invalid Bitmesh credentials"
        case .networkError(let message):
            return message
        case .httpError(_, let message):
            return message
        case .invalidResponse:
            return "Invalid server response"
        case .emptyResult:
            return "Generation failed, try a different prompt"
        case .decodingFailed:
            return "Failed to decode the generated image"
        case .rateLimited:
            return "Too many requests, wait a moment"
        }
    }
}

protocol ImageGenerationServiceProtocol {
    func generateImage(request: GenerationRequest) async throws -> UIImage
}

final class BitmeshImageClient: ImageGenerationServiceProtocol {
    private let consumerKey: String
    private let consumerSecret: String
    private let baseURL: URL
    private let session: URLSession
    private let maxRetries: Int
    private let retryDelayNanoseconds: UInt64
    private let logger = Logger(subsystem: "com.pixora", category: "Bitmesh")

    init(
        consumerKey: String,
        consumerSecret: String,
        baseURL: URL,
        timeoutSeconds: TimeInterval = 120,
        session: URLSession? = nil,
        maxRetries: Int = 2,
        retryDelayMilliseconds: UInt64 = 500
    ) {
        self.consumerKey = consumerKey
        self.consumerSecret = consumerSecret
        self.baseURL = baseURL
        self.maxRetries = maxRetries
        self.retryDelayNanoseconds = retryDelayMilliseconds * 1_000_000

        if let session {
            self.session = session
        } else {
            let configuration = URLSessionConfiguration.default
            configuration.timeoutIntervalForRequest = timeoutSeconds
            configuration.timeoutIntervalForResource = 480
            self.session = URLSession(configuration: configuration)
        }
    }

    convenience init(configuration: BitmeshConfiguration = .shared) {
        self.init(
            consumerKey: configuration.consumerKey,
            consumerSecret: configuration.consumerSecret,
            baseURL: configuration.baseURL
        )
    }

    func generateImage(request: GenerationRequest) async throws -> UIImage {
        let images = try await generateImages(
            BitmeshImageGenerationRequest(
                prompt: request.bitmeshPrompt,
                aspectRatio: request.aspectRatio.ratioLabel
            )
        )
        guard let first = images.first else {
            throw ImageGenerationError.emptyResult
        }
        guard let image = UIImage(data: first.imageData) else {
            throw ImageGenerationError.decodingFailed
        }
        return image
    }

    func generateImages(_ request: BitmeshImageGenerationRequest) async throws -> [BitmeshGeneratedImage] {
        guard !consumerKey.isEmpty, !consumerSecret.isEmpty else {
            logger.error("Bitmesh credentials missing")
            throw ImageGenerationError.missingCredentials
        }

        let bodyData = try BitmeshJSON.encode(request)
        logger.info("POST /image model=\(request.model, privacy: .public)")

        return try await performWithRetry { [self] in
            try await sendRequest(bodyData: bodyData)
        }
    }

    private func sendRequest(bodyData: Data) async throws -> [BitmeshGeneratedImage] {
        let url = baseURL.appendingPathComponent("image")
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.httpBody = bodyData
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Accept")

        let signedRequest = BitmeshOAuth.signRequest(
            method: "POST",
            url: url,
            body: bodyData,
            consumerKey: consumerKey,
            consumerSecret: consumerSecret
        )
        urlRequest.setValue(signedRequest.authorization, forHTTPHeaderField: "Authorization")
        urlRequest.setValue(signedRequest.payloadSignature, forHTTPHeaderField: "X-Payload-Signature")

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch {
            logger.error("Network error: \(error.localizedDescription, privacy: .public)")
            throw ImageGenerationError.networkError(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ImageGenerationError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200...299:
            return try await parseImages(from: data)
        case 401, 403:
            logger.error("Auth error status=\(httpResponse.statusCode, privacy: .public)")
            throw ImageGenerationError.invalidCredentials
        case 429:
            logger.error("Rate limited")
            throw ImageGenerationError.rateLimited
        default:
            let message = apiErrorMessage(from: data)
                ?? "Server error (\(httpResponse.statusCode))"
            logger.error("HTTP \(httpResponse.statusCode, privacy: .public): \(message, privacy: .public)")
            throw ImageGenerationError.httpError(status: httpResponse.statusCode, message: message)
        }
    }

    private func parseImages(from data: Data) async throws -> [BitmeshGeneratedImage] {
        let response: BitmeshImageResponse
        do {
            response = try JSONDecoder().decode(BitmeshImageResponse.self, from: data)
        } catch {
            logger.error("Response decode failed")
            throw ImageGenerationError.decodingFailed
        }

        if let error = response.error, let message = error.message {
            throw ImageGenerationError.httpError(status: 0, message: message)
        }

        var results: [BitmeshGeneratedImage] = []

        if let image = imageData(from: response.image) {
            results.append(BitmeshGeneratedImage(imageData: image, revisedPrompt: nil))
        }

        for item in (response.data ?? []) + (response.images ?? []) {
            if let imageData = imageData(from: item.b64Json ?? item.image ?? item.base64) {
                results.append(BitmeshGeneratedImage(imageData: imageData, revisedPrompt: item.revisedPrompt))
            } else if let urlString = item.url, let imageData = try await downloadImageData(from: urlString) {
                results.append(BitmeshGeneratedImage(imageData: imageData, revisedPrompt: item.revisedPrompt))
            }
        }

        if results.isEmpty, let urlString = response.url, let imageData = try await downloadImageData(from: urlString) {
            results.append(BitmeshGeneratedImage(imageData: imageData, revisedPrompt: nil))
        }

        guard !results.isEmpty else {
            logger.error("No image in response")
            throw ImageGenerationError.emptyResult
        }

        return results
    }

    private func imageData(from value: String?) -> Data? {
        guard let value, !value.isEmpty, !value.hasPrefix("http") else { return nil }

        let cleaned = value.contains(",")
            ? String(value.split(separator: ",").last ?? Substring(value))
            : value
        return Data(base64Encoded: String(cleaned))
    }

    private func downloadImageData(from urlString: String) async throws -> Data? {
        guard let url = URL(string: urlString) else { return nil }
        let (data, _) = try await session.data(from: url)
        return data.isEmpty ? nil : data
    }

    private func apiErrorMessage(from data: Data) -> String? {
        guard let response = try? JSONDecoder().decode(BitmeshImageResponse.self, from: data) else {
            return String(data: data, encoding: .utf8)
        }
        return response.error?.message
    }

    private func performWithRetry<T>(
        operation: () async throws -> T
    ) async throws -> T {
        var lastError: Error?

        for attempt in 0...(maxRetries) {
            do {
                return try await operation()
            } catch let error as ImageGenerationError {
                lastError = error
                guard shouldRetry(error), attempt < maxRetries else { throw error }
                logger.info("Retry \(attempt + 1)/\(self.maxRetries, privacy: .public) after network error")
                try await Task.sleep(nanoseconds: retryDelayNanoseconds)
            } catch {
                throw error
            }
        }

        throw lastError ?? ImageGenerationError.networkError("Request failed")
    }

    private func shouldRetry(_ error: ImageGenerationError) -> Bool {
        if case .networkError = error { return true }
        return false
    }
}
