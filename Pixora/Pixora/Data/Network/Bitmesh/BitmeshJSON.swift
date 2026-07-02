import Foundation

enum BitmeshJSON {
    /// Encodes JSON with unescaped forward slashes so the payload signature matches the server.
    static func encode<T: Encodable>(_ value: T) throws -> Data {
        let data = try JSONEncoder().encode(value)
        guard var json = String(data: data, encoding: .utf8) else {
            throw ImageGenerationError.decodingFailed
        }
        json = json.replacingOccurrences(of: "\\/", with: "/")
        return Data(json.utf8)
    }
}
