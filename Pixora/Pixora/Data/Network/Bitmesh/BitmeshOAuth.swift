import Foundation
import CommonCrypto

struct BitmeshOAuthParameters {
    let consumerKey: String
    let nonce: String
    let timestamp: String
    let signatureMethod: String
    let version: String
    let signature: String

    var dictionary: [String: String] {
        [
            "oauth_consumer_key": consumerKey,
            "oauth_nonce": nonce,
            "oauth_signature_method": signatureMethod,
            "oauth_timestamp": timestamp,
            "oauth_version": version,
            "oauth_signature": signature
        ]
    }
}

enum BitmeshOAuth {
    static func generateOAuthParameters(
        method: String,
        url: URL,
        consumerKey: String,
        consumerSecret: String
    ) -> BitmeshOAuthParameters {
        let parameters = BitmeshOAuthParameters(
            consumerKey: consumerKey,
            nonce: randomNonce(),
            timestamp: String(Int(Date().timeIntervalSince1970)),
            signatureMethod: "HMAC-SHA1",
            version: "1.0",
            signature: ""
        )

        let signature = oauthSignature(
            method: method,
            url: url,
            parameters: parameters.dictionary,
            consumerSecret: consumerSecret
        )

        return BitmeshOAuthParameters(
            consumerKey: consumerKey,
            nonce: parameters.nonce,
            timestamp: parameters.timestamp,
            signatureMethod: parameters.signatureMethod,
            version: parameters.version,
            signature: signature
        )
    }

    static func buildAuthorizationHeader(parameters: BitmeshOAuthParameters) -> String {
        let headerValue = parameters.dictionary
            .sorted { $0.key < $1.key }
            .map { "\(percentEncode($0.key))=\"\(percentEncode($0.value))\"" }
            .joined(separator: ", ")

        return "OAuth \(headerValue)"
    }

    static func payloadSignature(body: Data, consumerKey: String, oauthSignature: String) -> String {
        let bodyString = String(data: body, encoding: .utf8) ?? ""
        return sha256Hex(Data((bodyString + consumerKey + oauthSignature).utf8))
    }

    static func signRequest(
        method: String,
        url: URL,
        body: Data,
        consumerKey: String,
        consumerSecret: String
    ) -> (authorization: String, payloadSignature: String) {
        let parameters = generateOAuthParameters(
            method: method,
            url: url,
            consumerKey: consumerKey,
            consumerSecret: consumerSecret
        )
        let authorization = buildAuthorizationHeader(parameters: parameters)
        let payloadSignature = payloadSignature(
            body: body,
            consumerKey: consumerKey,
            oauthSignature: parameters.signature
        )
        return (authorization, payloadSignature)
    }

    private static func oauthSignature(
        method: String,
        url: URL,
        parameters: [String: String],
        consumerSecret: String
    ) -> String {
        var merged = parameters
        merged.removeValue(forKey: "oauth_signature")

        if let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
           let queryItems = components.queryItems {
            for item in queryItems {
                guard let value = item.value else { continue }
                merged[item.name] = value
            }
        }

        let parameterString = merged
            .sorted { $0.key < $1.key }
            .map { "\(percentEncode($0.key))=\(percentEncode($0.value))" }
            .joined(separator: "&")

        let baseString = [
            percentEncode(method.uppercased()),
            percentEncode(normalizedURL(url)),
            percentEncode(parameterString)
        ].joined(separator: "&")

        let signingKey = "\(percentEncode(consumerSecret))&"
        let signature = hmacSHA1(
            key: Data(signingKey.utf8),
            message: Data(baseString.utf8)
        )
        return signature.base64EncodedString()
    }

    static func normalizedURL(_ url: URL) -> String {
        guard let scheme = url.scheme, let host = url.host else {
            return url.absoluteString
        }

        var normalized = "\(scheme)://\(host)"

        if let port = url.port {
            let isDefaultPort = (scheme == "http" && port == 80) || (scheme == "https" && port == 443)
            if !isDefaultPort {
                normalized += ":\(port)"
            }
        }

        let trimmedPath = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        normalized += trimmedPath.isEmpty ? "/" : "/\(trimmedPath)"
        return normalized
    }

    private static func randomNonce() -> String {
        var bytes = [UInt8](repeating: 0, count: 8)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return bytes.map { String(format: "%02x", $0) }.joined()
    }

    private static func percentEncode(_ value: String) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        return value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
    }

    private static func hmacSHA1(key: Data, message: Data) -> Data {
        var digest = [UInt8](repeating: 0, count: Int(CC_SHA1_DIGEST_LENGTH))
        message.withUnsafeBytes { messageBytes in
            key.withUnsafeBytes { keyBytes in
                CCHmac(
                    CCHmacAlgorithm(kCCHmacAlgSHA1),
                    keyBytes.baseAddress,
                    key.count,
                    messageBytes.baseAddress,
                    message.count,
                    &digest
                )
            }
        }
        return Data(digest)
    }

    private static func sha256Hex(_ data: Data) -> String {
        var digest = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        data.withUnsafeBytes { bytes in
            _ = CC_SHA256(bytes.baseAddress, CC_LONG(data.count), &digest)
        }
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
