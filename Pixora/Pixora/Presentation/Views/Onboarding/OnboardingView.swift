import SwiftUI

struct OnboardingView: View {
    @AppStorage(Constants.UserDefaultsKeys.hasCompletedOnboarding) private var hasCompletedOnboarding = false

    @State private var currentPage = 0

    var body: some View {
        TabView(selection: $currentPage) {
            onboardingPage(
                icon: "wand.and.stars",
                title: "Generate any image with AI",
                subtitle: "Create stunning visuals from text descriptions using Google Gemini",
                isLastPage: false
            )
            .tag(0)

            onboardingPage(
                icon: "text.bubble.fill",
                title: "Describe anything",
                subtitle: "Type a prompt, pick a style, and let AI bring your imagination to life",
                isLastPage: true
            )
            .tag(1)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .background(Color.gvBackground.ignoresSafeArea())
    }

    private func onboardingPage(icon: String, title: String, subtitle: String, isLastPage: Bool) -> some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: icon)
                .font(.system(size: 72))
                .foregroundStyle(Color.gvPrimaryGradient)

            Text(title)
                .font(.largeTitle.bold())
                .foregroundStyle(Color.gvTextPrimary)
                .multilineTextAlignment(.center)

            Text(subtitle)
                .font(.body)
                .foregroundStyle(Color.gvTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)

            Spacer()

            if isLastPage {
                Button("Get Started") {
                    hasCompletedOnboarding = true
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.gvAccentPrimary)
                .padding(.bottom, 40)
            } else {
                Button("Continue") {
                    withAnimation { currentPage += 1 }
                }
                .buttonStyle(.borderedProminent)
                .tint(Color.gvAccentPrimary)
                .padding(.bottom, 40)
            }
        }
        .padding()
    }
}
