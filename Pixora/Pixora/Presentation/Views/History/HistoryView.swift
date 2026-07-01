import SwiftUI
import SwiftData

struct HistoryView: View {
    @Query(sort: \GeneratedImage.createdAt, order: .reverse) private var images: [GeneratedImage]
    @State private var viewModel = HistoryViewModel()
    @Environment(\.modelContext) private var modelContext

    @State private var selectedImage: GeneratedImage?
    @State private var showShareSheet = false
    @State private var shareImage: UIImage?

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            Group {
                if images.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 12) {
                            ForEach(viewModel.filteredImages(images)) { image in
                                historyCell(image)
                            }
                        }
                        .padding()
                    }
                }
            }
            .background(Color.gvBackground.ignoresSafeArea())
            .navigationTitle("History")
            .searchable(text: $viewModel.searchText, prompt: "Search prompts")
            .toolbar {
                if !images.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Clear All", role: .destructive) {
                            viewModel.showClearConfirmation = true
                        }
                    }
                }
            }
            .alert("Clear All History?", isPresented: $viewModel.showClearConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Clear All", role: .destructive) {
                    viewModel.clearAll(context: modelContext)
                }
            } message: {
                Text("This will permanently delete all saved images.")
            }
            .sheet(item: $selectedImage) { image in
                if let uiImage = image.uiImage {
                    ResultView(image: uiImage, prompt: image.prompt, generatedImage: image)
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let shareImage {
                    ShareSheet(items: [shareImage])
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.stack")
                .font(.system(size: 64))
                .foregroundStyle(Color.gvTextSecondary)
            Text("No images yet")
                .font(.title2.bold())
                .foregroundStyle(Color.gvTextPrimary)
            Text("Generated images will appear here")
                .font(.subheadline)
                .foregroundStyle(Color.gvTextSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func historyCell(_ image: GeneratedImage) -> some View {
        Button {
            selectedImage = image
        } label: {
            VStack(alignment: .leading, spacing: 6) {
                if let uiImage = image.uiImage {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(minHeight: 140)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                HStack {
                    Text(image.createdAt, style: .date)
                        .font(.caption)
                        .foregroundStyle(Color.gvTextSecondary)
                    Spacer()
                    if image.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundStyle(.yellow)
                    }
                }
            }
            .padding(8)
            .background(Color.gvSurface)
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button {
                viewModel.toggleFavorite(image, context: modelContext)
            } label: {
                Label(
                    image.isFavorite ? "Unfavorite" : "Favorite",
                    systemImage: image.isFavorite ? "star.slash" : "star"
                )
            }

            if let uiImage = image.uiImage {
                Button {
                    shareImage = uiImage
                    showShareSheet = true
                } label: {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
            }

            Button(role: .destructive) {
                viewModel.delete(image, context: modelContext)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}
