import SwiftUI
import SwiftData

struct ResultView: View {
    let image: UIImage
    let prompt: String
    var generatedImage: GeneratedImage?
    var onRegenerate: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(\.openURL) private var openURL

    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var isPromptExpanded = false
    @State private var showShareSheet = false
    @State private var showSaveError = false
    @State private var isFavorite: Bool

    init(
        image: UIImage,
        prompt: String,
        generatedImage: GeneratedImage? = nil,
        onRegenerate: (() -> Void)? = nil
    ) {
        self.image = image
        self.prompt = prompt
        self.generatedImage = generatedImage
        self.onRegenerate = onRegenerate
        _isFavorite = State(initialValue: generatedImage?.isFavorite ?? false)
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color.black.ignoresSafeArea()

                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .scaleEffect(scale)
                    .gesture(
                        MagnificationGesture()
                            .onChanged { value in
                                scale = lastScale * value
                            }
                            .onEnded { _ in
                                lastScale = scale
                                scale = min(max(scale, 1), 4)
                                lastScale = scale
                            }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                VStack(spacing: 0) {
                    if isPromptExpanded {
                        Text(prompt)
                            .font(.body)
                            .foregroundStyle(Color.gvTextPrimary)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.gvSurface.opacity(0.9))
                            .onTapGesture { isPromptExpanded.toggle() }
                    } else {
                        Button {
                            withAnimation { isPromptExpanded = true }
                        } label: {
                            HStack {
                                Text(prompt)
                                    .font(.caption)
                                    .foregroundStyle(Color.gvTextSecondary)
                                    .lineLimit(1)
                                Image(systemName: "chevron.up")
                                    .font(.caption2)
                                    .foregroundStyle(Color.gvTextSecondary)
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity)
                            .background(Color.gvSurface.opacity(0.9))
                        }
                    }

                    actionBar
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.white.opacity(0.8))
                    }
                }
            }
            .alert("Save Failed", isPresented: $showSaveError) {
                Button("Open Settings") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        openURL(url)
                    }
                }
                Button("OK", role: .cancel) {}
            } message: {
                Text("Photo library access denied. Enable access in Settings.")
            }
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(items: [image])
            }
        }
    }

    private var actionBar: some View {
        GlassMorphismView(cornerRadius: 0) {
            HStack(spacing: 0) {
                actionButton(icon: "square.and.arrow.down", label: "Save") {
                    Task {
                        do {
                            try await PhotoSaver.save(image)
                            HapticFeedback.impact(.light)
                        } catch PhotoSaver.SaveError.denied {
                            showSaveError = true
                        } catch {
                            showSaveError = true
                        }
                    }
                }

                actionButton(icon: "square.and.arrow.up", label: "Share") {
                    showShareSheet = true
                }

                actionButton(icon: "arrow.clockwise", label: "Regenerate") {
                    dismiss()
                    onRegenerate?()
                }

                actionButton(
                    icon: isFavorite ? "star.fill" : "star",
                    label: "Favorite",
                    tint: isFavorite ? .yellow : .white
                ) {
                    toggleFavorite()
                }
            }
            .padding(.vertical, 12)
        }
    }

    private func actionButton(icon: String, label: String, tint: Color = .white, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title3)
                Text(label)
                    .font(.caption2)
            }
            .foregroundStyle(tint)
            .frame(maxWidth: .infinity)
        }
    }

    private func toggleFavorite() {
        if let generatedImage {
            generatedImage.isFavorite.toggle()
            isFavorite = generatedImage.isFavorite
            try? modelContext.save()
        } else {
            isFavorite.toggle()
            if isFavorite, let data = image.jpegData(compressionQuality: 0.9) {
                let newImage = GeneratedImage(imageData: data, prompt: prompt, style: "", isFavorite: true)
                modelContext.insert(newImage)
                try? modelContext.save()
            }
        }
        HapticFeedback.impact(.light)
    }
}
