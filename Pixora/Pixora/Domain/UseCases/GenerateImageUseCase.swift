import UIKit

protocol GenerateImageUseCaseProtocol {
    func execute(request: GenerationRequest) async throws -> UIImage
}

struct GenerateImageUseCase: GenerateImageUseCaseProtocol {
    private let imageGenerationService: ImageGenerationServiceProtocol
    private let imageRepository: ImageRepositoryProtocol

    init(imageGenerationService: ImageGenerationServiceProtocol, imageRepository: ImageRepositoryProtocol) {
        self.imageGenerationService = imageGenerationService
        self.imageRepository = imageRepository
    }

    func execute(request: GenerationRequest) async throws -> UIImage {
        try await imageGenerationService.generateImage(request: request)
    }
}
