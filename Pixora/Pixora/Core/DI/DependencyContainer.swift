import Foundation
import SwiftData

@MainActor
final class DependencyContainer {
    static let shared = DependencyContainer()

    let imageGenerationService: ImageGenerationServiceProtocol
    let imageRepository: ImageRepositoryProtocol
    let generateImageUseCase: GenerateImageUseCaseProtocol

    init(
        imageGenerationService: ImageGenerationServiceProtocol? = nil,
        imageRepository: ImageRepositoryProtocol? = nil
    ) {
        let service = imageGenerationService ?? BitmeshImageClient()
        self.imageGenerationService = service
        let repository = imageRepository ?? ImageRepository()
        self.imageRepository = repository
        self.generateImageUseCase = GenerateImageUseCase(
            imageGenerationService: service,
            imageRepository: repository
        )
    }
}
