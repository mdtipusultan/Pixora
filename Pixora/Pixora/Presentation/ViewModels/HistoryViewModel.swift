import Foundation
import SwiftData

@Observable
@MainActor
final class HistoryViewModel {
    var searchText: String = ""
    var showClearConfirmation: Bool = false

    private let imageRepository: ImageRepositoryProtocol

    init(imageRepository: ImageRepositoryProtocol = DependencyContainer.shared.imageRepository) {
        self.imageRepository = imageRepository
    }

    func filteredImages(_ images: [GeneratedImage]) -> [GeneratedImage] {
        guard !searchText.isEmpty else { return images }
        return images.filter {
            $0.prompt.localizedCaseInsensitiveContains(searchText)
        }
    }

    func delete(_ image: GeneratedImage, context: ModelContext) {
        try? imageRepository.delete(image, context: context)
    }

    func toggleFavorite(_ image: GeneratedImage, context: ModelContext) {
        try? imageRepository.toggleFavorite(image, context: context)
    }

    func clearAll(context: ModelContext) {
        try? imageRepository.deleteAll(context: context)
    }

    func imageCount(context: ModelContext) -> Int {
        imageRepository.count(context: context)
    }
}
