// AmbientBackground.swift
// Soft emerald atmosphere — stable gradients (MeshGradient animation was blanking the sim).

import SwiftUI

struct AmbientBackground: View {
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        ZStack {
            (scheme == .dark ? Color(hex: 0x09090B) : Color(hex: 0xF4F4F5))

            RadialGradient(
                colors: [
                    AppTheme.accent.opacity(scheme == .dark ? 0.28 : 0.20),
                    AppTheme.accent.opacity(0.06),
                    .clear
                ],
                center: .topTrailing,
                startRadius: 10,
                endRadius: 460
            )

            RadialGradient(
                colors: [
                    Color(hex: 0xA1A1AA).opacity(scheme == .dark ? 0.18 : 0.12),
                    .clear
                ],
                center: .bottomLeading,
                startRadius: 20,
                endRadius: 420
            )

            // Subtle top sheen
            LinearGradient(
                colors: [
                    Color.white.opacity(scheme == .dark ? 0.04 : 0.55),
                    .clear
                ],
                startPoint: .top,
                endPoint: .center
            )
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}
