import SwiftUI
import PhotosUI

struct GenerateView: View {
    @Bindable var viewModel: GenerateViewModel
    @Environment(\.modelContext) private var modelContext

    @State private var selectedPhotoItem: PhotosPickerItem?
    @FocusState private var isPromptFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    promptSection
                    if Constants.showReferenceImageSection {
                        referenceImageSection
                    }
                    styleSection
                    aspectRatioSection

                    if viewModel.isLoading {
                        GVLoadingView()
                            .frame(height: 200)
                    }

                    if let error = viewModel.error {
                        GVErrorView(message: error.localizedDescription) {
                            Task { await viewModel.generate(context: modelContext) }
                        }
                    }

                    generateButton
                }
                .padding()
            }
            .background(Color.gvBackground.ignoresSafeArea())
            .navigationTitle("Generate")
            .fullScreenCover(isPresented: $viewModel.showResult) {
                if let image = viewModel.generatedImage {
                    ResultView(
                        image: image,
                        prompt: viewModel.prompt,
                        generatedImage: viewModel.savedGeneratedImage,
                        onRegenerate: {
                            viewModel.showResult = false
                            Task { await viewModel.generate(context: modelContext) }
                        }
                    )
                }
            }
            .onChange(of: selectedPhotoItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        viewModel.referenceImage = image
                    }
                }
            }
            .onChange(of: viewModel.prompt) { _, _ in
                viewModel.trimPromptIfNeeded()
            }
        }
    }

    private var promptSection: some View {
        GVCard {
            VStack(alignment: .leading, spacing: 8) {
                Text("Prompt")
                    .font(.headline)
                    .foregroundStyle(Color.gvTextPrimary)

                TextField("Describe your image...", text: $viewModel.prompt, axis: .vertical)
                    .lineLimit(4...8)
                    .focused($isPromptFocused)
                    .foregroundStyle(Color.gvTextPrimary)

                HStack {
                    Spacer()
                    Text("\(viewModel.prompt.count)/\(Constants.maxPromptLength)")
                        .font(.caption)
                        .foregroundStyle(
                            viewModel.prompt.count >= Constants.maxPromptLength
                                ? Color.gvDestructive
                                : Color.gvTextSecondary
                        )
                }
            }
        }
    }

    private var referenceImageSection: some View {
        GVCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Reference Image")
                    .font(.headline)
                    .foregroundStyle(Color.gvTextPrimary)

                if let referenceImage = viewModel.referenceImage {
                    ZStack(alignment: .topTrailing) {
                        Image(uiImage: referenceImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 160)
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                        Button {
                            viewModel.clearReferenceImage()
                            selectedPhotoItem = nil
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.white, .black.opacity(0.5))
                                .padding(8)
                        }
                    }
                }

                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    Label(
                        viewModel.referenceImage == nil ? "Add Reference Image" : "Change Image",
                        systemImage: "photo.on.rectangle.angled"
                    )
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.gvAccentPrimary)
                }
            }
        }
    }

    private var styleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Style")
                .font(.headline)
                .foregroundStyle(Color.gvTextPrimary)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(ImageStyle.allCases) { style in
                        GVChip(
                            title: style.displayName,
                            icon: style.iconName,
                            isSelected: viewModel.selectedStyle == style
                        ) {
                            viewModel.selectedStyle = style
                        }
                    }
                }
            }
        }
    }

    private var aspectRatioSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Aspect Ratio")
                .font(.headline)
                .foregroundStyle(Color.gvTextPrimary)

            HStack(spacing: 12) {
                ForEach(AspectRatio.allCases) { ratio in
                    Button {
                        viewModel.selectedRatio = ratio
                    } label: {
                        VStack(spacing: 8) {
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(
                                    viewModel.selectedRatio == ratio
                                        ? Color.gvAccentPrimary
                                        : Color.gvTextSecondary.opacity(0.4),
                                    lineWidth: 2
                                )
                                .frame(width: ratio.previewWidth, height: ratio.previewHeight)

                            Text(ratio.ratioLabel)
                                .font(.caption)
                                .foregroundStyle(
                                    viewModel.selectedRatio == ratio
                                        ? Color.gvAccentPrimary
                                        : Color.gvTextSecondary
                                )
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            viewModel.selectedRatio == ratio
                                ? Color.gvAccentPrimary.opacity(0.15)
                                : Color.gvSurface
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var generateButton: some View {
        GVButton(
            title: viewModel.isLoading ? "Generating..." : "Generate",
            icon: viewModel.isLoading ? nil : "wand.and.stars",
            isLoading: viewModel.isLoading,
            isDisabled: !viewModel.canGenerate
        ) {
            isPromptFocused = false
            Task { await viewModel.generate(context: modelContext) }
        }
    }
}
