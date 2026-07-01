import Foundation
import SwiftData
import UIKit

@Model
final class GeneratedImage {
    var id: UUID
    var imageData: Data
    var prompt: String
    var style: String
    var createdAt: Date
    var isFavorite: Bool

    init(
        id: UUID = UUID(),
        imageData: Data,
        prompt: String,
        style: String,
        createdAt: Date = .now,
        isFavorite: Bool = false
    ) {
        self.id = id
        self.imageData = imageData
        self.prompt = prompt
        self.style = style
        self.createdAt = createdAt
        self.isFavorite = isFavorite
    }

    var uiImage: UIImage? {
        UIImage(data: imageData)
    }
}
