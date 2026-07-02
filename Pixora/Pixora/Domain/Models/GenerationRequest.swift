import UIKit

struct GenerationRequest {
    let prompt: String
    let referenceImage: UIImage?
    let style: ImageStyle
    let aspectRatio: AspectRatio

    var bitmeshPrompt: String {
        "\(prompt) Style: \(style.displayName). High quality, detailed."
    }
}
