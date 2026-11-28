import SwiftUI

struct AmbientBackground: View {
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var breathe = false

    var body: some View {
        ZStack {
            AppTheme.canvas

            // Soft emerald bloom — top trailing
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            AppTheme.accent.opacity(scheme == .dark ? 0.38 : 0.32),
                            AppTheme.accent.opacity(0)
                        ],
                        center: .center,
                        startRadius: 20,
                        endRadius: 180
                    )
                )
                .frame(width: 380, height: 380)
                .offset(x: 140, y: breathe ? -230 : -190)

            // Mint wash — bottom leading
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color(hex: 0x6EE7B7).opacity(scheme == .dark ? 0.22 : 0.36),
                            Color(hex: 0x6EE7B7).opacity(0)
                        ],
                        center: .center,
                        startRadius: 10,
                        endRadius: 160
                    )
                )
                .frame(width: 320, height: 320)
                .offset(x: breathe ? -150 : -118, y: 300)

            // Pale highlight — mid
            Circle()
                .fill(Color(hex: 0xA7F3D0).opacity(scheme == .dark ? 0.12 : 0.22))
                .frame(width: 220, height: 220)
                .blur(radius: 48)
                .offset(x: 28, y: breathe ? 100 : 150)

            // Subtle noise-like vignette
            LinearGradient(
                colors: [
                    .clear,
                    AppTheme.canvas.opacity(scheme == .dark ? 0.55 : 0.75)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 5.2).repeatForever(autoreverses: true)) {
                breathe = true
            }
        }
    }
}
