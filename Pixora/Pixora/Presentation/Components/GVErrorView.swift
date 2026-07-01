import SwiftUI

struct GVErrorView: View {
    let message: String
    var retryAction: (() -> Void)? = nil

    @State private var shake = false

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.title)
                .foregroundStyle(Color.gvDestructive)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(Color.gvTextSecondary)
                .multilineTextAlignment(.center)

            if let retryAction {
                Button("Retry", action: retryAction)
                    .font(.headline)
                    .foregroundStyle(Color.gvAccentPrimary)
            }
        }
        .padding()
        .rotationEffect(.degrees(shake ? 2 : 0))
        .onAppear {
            withAnimation(.easeInOut(duration: 0.1).repeatCount(5, autoreverses: true)) {
                shake = true
            }
        }
    }
}
