// AmbientBackground.swift
// Soft emerald wash on zinc canvas — taste anti-flat background without neon glow.

import SwiftUI

struct AmbientBackground: View {
    var body: some View {
        ZStack {
            AppTheme.canvas

            RadialGradient(
                colors: [
                    AppTheme.accent.opacity(0.14),
                    AppTheme.accent.opacity(0.04),
                    .clear
                ],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 420
            )
            .blur(radius: 2)

            RadialGradient(
                colors: [
                    Color(hex: 0xA1A1AA).opacity(0.10),
                    .clear
                ],
                center: .bottomLeading,
                startRadius: 10,
                endRadius: 380
            )
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}
