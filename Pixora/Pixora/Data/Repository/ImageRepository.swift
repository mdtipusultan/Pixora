import Foundation
import SwiftData
import UIKit
import os

protocol ImageRepositoryProtocol {
    func save(image: UIImage, prompt: String, style: ImageStyle, context: ModelContext) throws -> GeneratedImage
    func delete(_ image: GeneratedImage, context: ModelContext) throws
    func deleteAll(context: ModelContext) throws
    func toggleFavorite(_ image: GeneratedImage, context: ModelContext) throws
    func count(context: ModelContext) -> Int
}

final class ImageRepository: ImageRepositoryProtocol {
    private let logger = Logger(subsystem: "com.geminivision", category: "ImageRepository")

    func save(image: UIImage, prompt: String, style: ImageStyle, context: ModelContext) throws -> GeneratedImage {
        guard let imageData = image.jpegData(compressionQuality: 0.9) else {
            throw ImageGenerationError.decodingFailed
        }

        let generatedImage = GeneratedImage(
            imageData: imageData,
            prompt: prompt,
            style: style.rawValue
        )

        context.insert(generatedImage)

        do {
            try context.save()
        } catch {
            logger.error("SwiftData save failed: \(error.localizedDescription)")
            try? context.save()
            throw error
        }

        return generatedImage
    }

    func delete(_ image: GeneratedImage, context: ModelContext) throws {
        context.delete(image)
        try context.save()
    }

    func deleteAll(context: ModelContext) throws {
        let descriptor = FetchDescriptor<GeneratedImage>()
        let images = try context.fetch(descriptor)
        images.forEach { context.delete($0) }
        try context.save()
    }

    func toggleFavorite(_ image: GeneratedImage, context: ModelContext) throws {
        image.isFavorite.toggle()
        try context.save()
    }

    func count(context: ModelContext) -> Int {
        (try? context.fetchCount(FetchDescriptor<GeneratedImage>())) ?? 0
    }
}
