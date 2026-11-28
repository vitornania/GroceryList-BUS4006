// EmptyStateView.swift
// Taste empty-state composition + gentle 3D float (respects Reduce Motion).

import SwiftUI

struct EmptyStateView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isFloating = false
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 28) {
            ZStack {
                Circle()
                    .fill(AppTheme.accentSoft)
                    .frame(width: 148, height: 148)
                    .blur(radius: isFloating ? 2 : 0)

                Circle()
                    .strokeBorder(AppTheme.accent.opacity(0.22), lineWidth: 1)
                    .frame(width: 148, height: 148)

                Image(systemName: "cart.fill")
                    .font(.system(size: 54, weight: .medium))
                    .foregroundStyle(AppTheme.accent)
                    .symbolRenderingMode(.hierarchical)
                    .shadow(color: AppTheme.accent.opacity(0.25), radius: 12, y: 8)
            }
            .rotation3DEffect(
                .degrees(reduceMotion ? 0 : (isFloating ? 8 : -8)),
                axis: (x: 0.35, y: 1, z: 0.12),
                perspective: 0.55
            )
            .offset(y: reduceMotion ? 0 : (isFloating ? -10 : 8))
            .scaleEffect(appeared ? 1 : 0.82)
            .opacity(appeared ? 1 : 0)

            VStack(spacing: 10) {
                Text("Your list is empty")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(AppTheme.ink)
                    .tracking(-0.3)

                Text("Tap + to add your first grocery item.")
                    .font(.body)
                    .foregroundStyle(AppTheme.secondaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 280)
            }
            .offset(y: appeared ? 0 : 16)
            .opacity(appeared ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 24)
        .onAppear {
            withAnimation(reduceMotion ? .easeOut(duration: 0.25) : AppTheme.listSpring) {
                appeared = true
            }
            guard !reduceMotion else { return }
            withAnimation(AppTheme.floatSpring) {
                isFloating = true
            }
        }
    }
}

#Preview {
    ZStack {
        AmbientBackground()
        EmptyStateView()
    }
}
