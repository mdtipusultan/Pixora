import Foundation

struct GeminiGenerateRequest: Encodable {
    let contents: [GeminiContent]
    let generationConfig: GeminiGenerationConfig

    enum CodingKeys: String, CodingKey {
        case contents
        case generationConfig
    }
}

struct GeminiContent: Encodable {
    let parts: [GeminiPart]
}

struct GeminiPart: Encodable {
    let text: String?
    let inlineData: GeminiInlineData?

    enum CodingKeys: String, CodingKey {
        case text
        case inlineData = "inline_data"
    }

    static func text(_ value: String) -> GeminiPart {
        GeminiPart(text: value, inlineData: nil)
    }

    static func image(mimeType: String, data: String) -> GeminiPart {
        GeminiPart(text: nil, inlineData: GeminiInlineData(mimeType: mimeType, data: data))
    }
}

struct GeminiInlineData: Encodable {
    let mimeType: String
    let data: String

    enum CodingKeys: String, CodingKey {
        case mimeType = "mime_type"
        case data
    }
}

struct GeminiGenerationConfig: Encodable {
    let responseModalities: [String]
    let imageConfig: GeminiImageConfig?

    enum CodingKeys: String, CodingKey {
        case responseModalities
        case imageConfig
    }
}

struct GeminiImageConfig: Encodable {
    let aspectRatio: String

    enum CodingKeys: String, CodingKey {
        case aspectRatio
    }
}
