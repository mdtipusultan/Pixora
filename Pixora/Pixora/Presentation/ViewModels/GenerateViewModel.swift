import Foundation
import SwiftUI
import SwiftData
import UIKit

@Observable
@MainActor
final class GenerateViewModel {
    var prompt: String = ""
    var selectedStyle: ImageStyle = .realistic
    var selectedRatio: AspectRatio = .square
    var referenceImage: UIImage?
    var generatedImage: UIImage?
    var savedGeneratedImage: GeneratedImage?
    var isLoading: Bool = false
    var error: ImageGenerationError?
    var showResult: Bool = false

    private let generateImageUseCase: GenerateImageUseCaseProtocol
    private let imageRepository: ImageRepositoryProtocol

    var canGenerate: Bool {
        !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isLoading
    }

    init(
        generateImageUseCase: GenerateImageUseCaseProtocol = DependencyContainer.shared.generateImageUseCase,
        imageRepository: ImageRepositoryProtocol = DependencyContainer.shared.imageRepository
    ) {
        self.generateImageUseCase = generateImageUseCase
        self.imageRepository = imageRepository

        if let styleRaw = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.defaultStyle),
           let style = ImageStyle(rawValue: styleRaw) {
            selectedStyle = style
        }
        if let ratioRaw = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.defaultAspectRatio),
           let ratio = AspectRatio(rawValue: ratioRaw) {
            selectedRatio = ratio
        }
    }

    func generate(context: ModelContext) async {
        guard canGenerate else { return }

        HapticFeedback.impact(.medium)
        isLoading = true
        error = nil

        let request = GenerationRequest(
            prompt: prompt.trimmingCharacters(in: .whitespacesAndNewlines),
            referenceImage: referenceImage,
            style: selectedStyle,
            aspectRatio: selectedRatio
        )

        do {
            let image = try await generateImageUseCase.execute(request: request)
            generatedImage = image

            let autoSave = UserDefaults.standard.object(forKey: Constants.UserDefaultsKeys.autoSaveImages) as? Bool ?? true
            if autoSave {
                savedGeneratedImage = try imageRepository.save(
                    image: image,
                    prompt: request.prompt,
                    style: selectedStyle,
                    context: context
                )
            }

            print("[Bitmesh] Generation succeeded")
            HapticFeedback.notification(.success)
            showResult = true
        } catch let generationError as ImageGenerationError {
            error = generationError
            print("[Bitmesh] Generation failed: \(generationError.localizedDescription ?? "Unknown error")")
            HapticFeedback.notification(.error)
        } catch {
            self.error = .networkError(error.localizedDescription)
            print("[Bitmesh] Generation failed: \(error.localizedDescription)")
            HapticFeedback.notification(.error)
        }

        isLoading = false
    }

    func clearReferenceImage() {
        referenceImage = nil
    }

    func trimPromptIfNeeded() {
        if prompt.count > Constants.maxPromptLength {
            prompt = String(prompt.prefix(Constants.maxPromptLength))
        }
    }
}
