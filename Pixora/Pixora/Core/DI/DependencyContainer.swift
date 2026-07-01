import Foundation
import SwiftData

@MainActor
final class DependencyContainer {
    static let shared = DependencyContainer()

    let geminiService: GeminiServiceProtocol
    let imageRepository: ImageRepositoryProtocol
    let generateImageUseCase: GenerateImageUseCaseProtocol

    init(
        geminiService: GeminiServiceProtocol? = nil,
        imageRepository: ImageRepositoryProtocol? = nil
    ) {
        let service = geminiService ?? GeminiAPIService()
        self.geminiService = service
        let repository = imageRepository ?? ImageRepository()
        self.imageRepository = repository
        self.generateImageUseCase = GenerateImageUseCase(
            geminiService: service,
            imageRepository: repository
        )
    }
}
