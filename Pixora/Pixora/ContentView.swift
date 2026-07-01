import SwiftUI
import SwiftData

struct ContentView: View {
    @AppStorage(Constants.UserDefaultsKeys.hasCompletedOnboarding) private var hasCompletedOnboarding = false

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                MainTabView()
            } else {
                OnboardingView()
            }
        }
        .preferredColorScheme(nil)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: GeneratedImage.self, inMemory: true)
}
