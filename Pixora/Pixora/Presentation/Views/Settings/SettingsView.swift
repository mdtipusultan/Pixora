import SwiftUI
import SwiftData
import StoreKit

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.requestReview) private var requestReview

    @State private var saveMessage: String?
    @State private var showClearConfirmation = false

    @AppStorage(Constants.UserDefaultsKeys.defaultStyle) private var defaultStyleRaw = ImageStyle.realistic.rawValue
    @AppStorage(Constants.UserDefaultsKeys.defaultAspectRatio) private var defaultRatioRaw = AspectRatio.square.rawValue
    @AppStorage(Constants.UserDefaultsKeys.autoSaveImages) private var autoSaveImages = true

    @Query private var images: [GeneratedImage]

    private var defaultStyle: Binding<ImageStyle> {
        Binding(
            get: { ImageStyle(rawValue: defaultStyleRaw) ?? .realistic },
            set: { defaultStyleRaw = $0.rawValue }
        )
    }

    private var defaultRatio: Binding<AspectRatio> {
        Binding(
            get: { AspectRatio(rawValue: defaultRatioRaw) ?? .square },
            set: { defaultRatioRaw = $0.rawValue }
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                preferencesSection
                storageSection
                aboutSection
            }
            .navigationTitle("Settings")
            .alert("History Cleared", isPresented: .constant(saveMessage != nil && saveMessage?.contains("cleared") == true)) {
                Button("OK") { saveMessage = nil }
            } message: {
                Text(saveMessage ?? "")
            }
            .alert("Clear History?", isPresented: $showClearConfirmation) {
                Button("Cancel", role: .cancel) {}
                Button("Clear", role: .destructive) {
                    clearHistory()
                }
            } message: {
                Text("This will permanently delete all saved images.")
            }
        }
    }

    private var preferencesSection: some View {
        Section("Preferences") {
            Picker("Default Style", selection: defaultStyle) {
                ForEach(ImageStyle.allCases) { style in
                    Text(style.displayName).tag(style)
                }
            }

            Picker("Default Aspect Ratio", selection: defaultRatio) {
                ForEach(AspectRatio.allCases) { ratio in
                    Text(ratio.displayName).tag(ratio)
                }
            }

            Toggle("Save generated images automatically", isOn: $autoSaveImages)
        }
    }

    private var storageSection: some View {
        Section("Storage") {
            LabeledContent("Images saved", value: "\(images.count)")

            Button("Clear History", role: .destructive) {
                showClearConfirmation = true
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            LabeledContent("Version", value: appVersion)

            Button("Rate App") {
                requestReview()
            }
        }
    }

    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    private func clearHistory() {
        let repository = DependencyContainer.shared.imageRepository
        try? repository.deleteAll(context: modelContext)
        saveMessage = "History cleared"
    }
}
