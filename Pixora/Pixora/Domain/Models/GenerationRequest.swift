import UIKit

struct GenerationRequest {
    let prompt: String
    let referenceImage: UIImage?
    let style: ImageStyle
    let aspectRatio: AspectRatio

    var formattedPrompt: String {
        "\(prompt) Style: \(style.displayName). Aspect ratio: \(aspectRatio.ratioLabel). High quality, detailed."
    }
}
