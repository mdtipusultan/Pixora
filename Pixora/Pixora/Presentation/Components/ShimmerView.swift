import SwiftUI

struct ShimmerView: View {
    @State private var phase: CGFloat = -1

    var body: some View {
        GeometryReader { geometry in
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gvSurfaceElevated)
                .overlay {
                    LinearGradient(
                        colors: [
                            Color.gvSurfaceElevated,
                            Color.gvSurfaceElevated.opacity(0.4),
                            Color.gvSurfaceElevated
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geometry.size.width * 2)
                    .offset(x: geometry.size.width * phase)
                }
                .clipped()
        }
        .onAppear {
            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                phase = 1
            }
        }
    }
}

struct GVLoadingView: View {
    var message: String = "Generating..."

    var body: some View {
        VStack(spacing: 16) {
            ShimmerView()
                .frame(height: 200)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(Color.gvTextSecondary)
        }
    }
}
