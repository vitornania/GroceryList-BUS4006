import SwiftUI

struct EmptyStateView: View {
    var onAdd: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var float = false
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 28) {
            ZStack {
                Circle()
                    .fill(AppTheme.accent.opacity(0.12))
                    .frame(width: 190, height: 190)
                    .blur(radius: 8)
                RoundedRectangle(cornerRadius: 40, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .frame(width: 150, height: 150)
                    .overlay(
                        RoundedRectangle(cornerRadius: 40, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.5), lineWidth: 1)
                    )
                    .shadow(color: AppTheme.accent.opacity(0.25), radius: 30, y: 18)
                    .rotation3DEffect(
                        .degrees(reduceMotion ? 0 : (float ? -12 : 12)),
                        axis: (x: 0.2, y: 1, z: 0.1),
                        perspective: 0.55
                    )
                    .offset(y: reduceMotion ? 0 : (float ? -12 : 10))
                Image(systemName: "cart.fill")
                    .font(.system(size: 56, weight: .semibold))
                    .foregroundStyle(AppTheme.accent)
            }
            .scaleEffect(appeared ? 1 : 0.8)
            .opacity(appeared ? 1 : 0)

            VStack(spacing: 10) {
                Text("Your aisle is empty")
                    .font(.title.weight(.bold))
                    .foregroundStyle(AppTheme.ink)
                    .tracking(-0.6)
                Text("Add items, open the in-store aisle map, then enter Trip mode when you shop.")
                    .font(.body)
                    .foregroundStyle(AppTheme.secondaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
            }

            Button(action: onAdd) {
                Label("Add first item", systemImage: "plus")
                    .font(.headline)
                    .padding(.horizontal, 22)
                    .padding(.vertical, 14)
                    .background(AppTheme.accent, in: Capsule())
                    .foregroundStyle(.white)
                    .shadow(color: AppTheme.accent.opacity(0.35), radius: 14, y: 8)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            withAnimation(AppTheme.listSpring) { appeared = true }
            guard !reduceMotion else { return }
            withAnimation(AppTheme.floatSpring) { float = true }
        }
    }
}
