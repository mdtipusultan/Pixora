import UIKit

enum GeminiError: LocalizedError, Equatable {
    case invalidAPIKey
    case rateLimited
    case networkFailure(String)
    case noImageInResponse
    case decodingFailed
    case missingAPIKey

    var errorDescription: String? {
        switch self {
        case .invalidAPIKey:
            return "Invalid API key"
        case .rateLimited:
            return "Too many requests, wait a moment"
        case .networkFailure(let message):
            return message
        case .noImageInResponse:
            return "Generation failed, try a different prompt"
        case .decodingFailed:
            return "Failed to decode the generated image"
        case .missingAPIKey:
            return "API key is not configured"
        }
    }
}

protocol GeminiServiceProtocol {
    func generateImage(request: GenerationRequest) async throws -> UIImage
}

final class GeminiAPIService: GeminiServiceProtocol {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func generateImage(request: GenerationRequest) async throws -> UIImage {
        let apiKey = Constants.geminiAPIKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !apiKey.isEmpty else {
            print("[GeminiVision] API key is not configured in Constants.geminiAPIKey")
            throw GeminiError.missingAPIKey
        }

        guard var components = URLComponents(string: Constants.geminiEndpoint) else {
            throw GeminiError.networkFailure("Invalid endpoint URL")
        }
        components.queryItems = [URLQueryItem(name: "key", value: apiKey)]

        guard let url = components.url else {
            throw GeminiError.networkFailure("Invalid endpoint URL")
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var parts: [GeminiPart] = []

        if let referenceImage = request.referenceImage,
           let base64 = referenceImage.base64EncodedJPEG() {
            parts.append(.image(mimeType: "image/jpeg", data: base64))
        }

        parts.append(.text(request.formattedPrompt))

        let body = GeminiGenerateRequest(
            contents: [GeminiContent(parts: parts)],
            generationConfig: GeminiGenerationConfig(
                responseModalities: ["TEXT", "IMAGE"],
                imageConfig: GeminiImageConfig(aspectRatio: request.aspectRatio.ratioLabel)
            )
        )

        print("[GeminiVision] Requesting model: \(Constants.geminiModel)")

        urlRequest.httpBody = try JSONEncoder().encode(body)

        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(for: urlRequest)
        } catch {
            print("[GeminiVision] Network error: \(error.localizedDescription)")
            throw GeminiError.networkFailure(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            print("[GeminiVision] Invalid server response (not HTTP)")
            throw GeminiError.networkFailure("Invalid server response")
        }

        switch httpResponse.statusCode {
        case 200...299:
            break
        case 401, 403:
            print("[GeminiVision] API error \(httpResponse.statusCode): Invalid API key")
            print("[GeminiVision] Response: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
            throw GeminiError.invalidAPIKey
        case 429:
            print("[GeminiVision] API error 429: Rate limited")
            print("[GeminiVision] Response: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
            throw GeminiError.rateLimited
        default:
            let responseBody = String(data: data, encoding: .utf8) ?? "Unable to decode"
            print("[GeminiVision] API error \(httpResponse.statusCode)")
            print("[GeminiVision] Response: \(responseBody)")
            if let apiError = try? JSONDecoder().decode(GeminiGenerateResponse.self, from: data),
               let message = apiError.error?.message {
                throw GeminiError.networkFailure(message)
            }
            throw GeminiError.networkFailure("Server error (\(httpResponse.statusCode))")
        }

        let geminiResponse: GeminiGenerateResponse
        do {
            geminiResponse = try JSONDecoder().decode(GeminiGenerateResponse.self, from: data)
        } catch {
            print("[GeminiVision] Failed to decode API response: \(error.localizedDescription)")
            print("[GeminiVision] Response: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
            throw GeminiError.decodingFailed
        }

        guard let parts = geminiResponse.candidates?.first?.content?.parts else {
            print("[GeminiVision] No image in response")
            print("[GeminiVision] Response: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
            throw GeminiError.noImageInResponse
        }

        for part in parts {
            guard let inlineData = part.inlineData,
                  let mimeType = inlineData.mimeType,
                  mimeType.hasPrefix("image/"),
                  let base64 = inlineData.data,
                  let imageData = Data(base64Encoded: base64),
                  let image = UIImage(data: imageData) else {
                continue
            }
            return image
        }

        print("[GeminiVision] Response received but no image part found")
        print("[GeminiVision] Response: \(String(data: data, encoding: .utf8) ?? "Unable to decode")")
        throw GeminiError.noImageInResponse
    }
}