import SwiftUI

struct TripCelebrationView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var burst = false

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                ForEach(0..<8, id: \.self) { i in
                    Circle()
                        .fill(i.isMultiple(of: 2) ? AppTheme.accent : AppTheme.accentGlow)
                        .frame(width: 10, height: 10)
                        .offset(
                            x: burst ? cos(Double(i) / 8 * .pi * 2) * 70 : 0,
                            y: burst ? sin(Double(i) / 8 * .pi * 2) * 70 : 0
                        )
                        .opacity(burst ? 0 : 1)
                }
                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(AppTheme.accent)
                    .shadow(color: AppTheme.accent.opacity(0.35), radius: 16)
                    .scaleEffect(burst ? 1.08 : 0.92)
            }
            .frame(height: 140)

            Text("Cart is full")
                .font(.title2.weight(.bold))
                .foregroundStyle(AppTheme.ink)
            Text("Everything on this list is checked off.")
                .foregroundStyle(AppTheme.secondaryText)
        }
        .onAppear {
            guard !reduceMotion else {
                burst = true
                return
            }
            withAnimation(AppTheme.listSpring) { burst = true }
        }
    }
}
