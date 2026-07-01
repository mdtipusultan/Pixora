import SwiftUI
import SwiftData

@main
struct GeminiVisionApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: GeneratedImage.self)
    }
}
