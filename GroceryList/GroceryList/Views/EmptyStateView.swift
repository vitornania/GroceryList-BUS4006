// EmptyStateView.swift
// Premium empty composition — perpetual 3D float (taste motion arsenal).

import SwiftUI

struct EmptyStateView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var floatOn = false
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 32) {
            ZStack {
                // Depth plates
                RoundedRectangle(cornerRadius: 36, style: .continuous)
                    .fill(AppTheme.accent.opacity(0.10))
                    .frame(width: 168, height: 168)
                    .rotation3DEffect(.degrees(floatOn ? 12 : -8), axis: (x: 0.4, y: 1, z: 0.1), perspective: 0.5)
                    .offset(y: floatOn ? 14 : 6)
                    .blur(radius: 0.5)

                RoundedRectangle(cornerRadius: 32, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .frame(width: 148, height: 148)
                    .overlay(
                        RoundedRectangle(cornerRadius: 32, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.45), lineWidth: 1)
                    )
                    .shadow(color: AppTheme.accent.opacity(0.22), radius: 28, y: 16)
                    .rotation3DEffect(
                        .degrees(reduceMotion ? 0 : (floatOn ? -10 : 10)),
                        axis: (x: 0.25, y: 1, z: 0.15),
                        perspective: 0.55
                    )
                    .offset(y: reduceMotion ? 0 : (floatOn ? -12 : 10))

                Image(systemName: "cart.fill")
                    .font(.system(size: 52, weight: .semibold))
                    .foregroundStyle(AppTheme.accent)
                    .symbolRenderingMode(.hierarchical)
                    .rotation3DEffect(
                        .degrees(reduceMotion ? 0 : (floatOn ? 6 : -6)),
                        axis: (x: 0, y: 1, z: 0),
                        perspective: 0.6
                    )
            }
            .scaleEffect(appeared ? 1 : 0.78)
            .opacity(appeared ? 1 : 0)

            VStack(spacing: 12) {
                Text("Nothing on the list yet")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(AppTheme.ink)
                    .tracking(-0.5)

                Text("Add produce, dairy, and the rest — tap + and your shopping run starts here.")
                    .font(.body)
                    .foregroundStyle(AppTheme.secondaryText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
            }
            .offset(y: appeared ? 0 : 20)
            .opacity(appeared ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(24)
        .onAppear {
            withAnimation(reduceMotion ? .easeOut(duration: 0.25) : AppTheme.listSpring) {
                appeared = true
            }
            guard !reduceMotion else { return }
            withAnimation(AppTheme.floatSpring) { floatOn = true }
        }
    }
}
