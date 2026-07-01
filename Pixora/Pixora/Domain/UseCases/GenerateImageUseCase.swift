import UIKit

protocol GenerateImageUseCaseProtocol {
    func execute(request: GenerationRequest) async throws -> UIImage
}

struct GenerateImageUseCase: GenerateImageUseCaseProtocol {
    private let geminiService: GeminiServiceProtocol
    private let imageRepository: ImageRepositoryProtocol

    init(geminiService: GeminiServiceProtocol, imageRepository: ImageRepositoryProtocol) {
        self.geminiService = geminiService
        self.imageRepository = imageRepository
    }

    func execute(request: GenerationRequest) async throws -> UIImage {
        try await geminiService.generateImage(request: request)
    }
}
