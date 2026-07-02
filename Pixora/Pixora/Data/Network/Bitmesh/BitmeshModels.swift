import Foundation

struct BitmeshImageGenerationRequest: Encodable {
    let model: String
    let prompt: String
    let count: Int
    let aspectRatio: String
    let outputFormat: String
    let responseFormat: String

    enum CodingKeys: String, CodingKey {
        case model
        case prompt
        case count = "n"
        case aspectRatio = "aspect_ratio"
        case outputFormat = "output_format"
        case responseFormat = "response_format"
    }

    init(
        prompt: String,
        model: String = Constants.bitmeshModel,
        count: Int = 1,
        aspectRatio: String = "1:1",
        outputFormat: String = "png",
        responseFormat: String = "b64_json"
    ) {
        self.model = model
        self.prompt = prompt
        self.count = count
        self.aspectRatio = aspectRatio
        self.outputFormat = outputFormat
        self.responseFormat = responseFormat
    }
}

struct BitmeshGeneratedImage {
    let imageData: Data
    let revisedPrompt: String?
}

struct BitmeshImageResponse: Decodable {
    let image: String?
    let images: [BitmeshImageItem]?
    let data: [BitmeshImageItem]?
    let url: String?
    let error: BitmeshErrorBody?

    struct BitmeshImageItem: Decodable {
        let url: String?
        let b64Json: String?
        let image: String?
        let base64: String?
        let revisedPrompt: String?

        enum CodingKeys: String, CodingKey {
            case url
            case b64Json = "b64_json"
            case image
            case base64
            case revisedPrompt = "revised_prompt"
        }
    }

    struct BitmeshErrorBody: Decodable {
        let message: String?
        let type: String?
        let code: String?
    }
}
