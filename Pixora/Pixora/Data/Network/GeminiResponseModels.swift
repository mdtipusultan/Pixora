import Foundation

struct GeminiGenerateResponse: Decodable {
    let candidates: [GeminiCandidate]?
    let error: GeminiAPIErrorBody?
}

struct GeminiCandidate: Decodable {
    let content: GeminiResponseContent?
}

struct GeminiResponseContent: Decodable {
    let parts: [GeminiResponsePart]?
}

struct GeminiResponsePart: Decodable {
    let text: String?
    let inlineData: GeminiResponseInlineData?

    enum CodingKeys: String, CodingKey {
        case text
        case inlineData
    }
}

struct GeminiResponseInlineData: Decodable {
    let mimeType: String?
    let data: String?

    enum CodingKeys: String, CodingKey {
        case mimeType
        case data
    }
}

struct GeminiAPIErrorBody: Decodable {
    let code: Int?
    let message: String?
    let status: String?
}
