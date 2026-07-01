import SwiftUI

struct GVChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .foregroundStyle(isSelected ? .white : Color.gvTextPrimary)
            .background(
                isSelected
                    ? AnyShapeStyle(Color.gvAccentPrimary)
                    : AnyShapeStyle(Color.gvSurfaceElevated)
            )
            .clipShape(Capsule())
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
        .buttonStyle(.plain)
        .padding(.leading, 5)
    }
}
