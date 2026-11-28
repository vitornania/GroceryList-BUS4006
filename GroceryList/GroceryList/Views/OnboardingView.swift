import SwiftUI

struct OnboardingView: View {
    @Environment(GroceryStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = 0
    @State private var float = false

    private let pages: [(title: String, body: String, symbol: String)] = [
        ("Shop with clarity", "Build lists by aisle, mark items as you walk, and keep everything offline on your phone.", "basket.fill"),
        ("Trip mode", "Big taps, dimmed completed rows, and a living progress ring while you move through the store.", "figure.walk"),
        ("Favorites & share", "Quick-add what you buy often, keep notes, and export the list as plain text anytime.", "star.fill")
    ]

    var body: some View {
        ZStack {
            AmbientBackground()

            VStack(spacing: 28) {
                Spacer(minLength: 20)

                ZStack {
                    Circle()
                        .fill(AppTheme.accentSoft)
                        .frame(width: 170, height: 170)
                        .blur(radius: 2)
                    Image(systemName: pages[page].symbol)
                        .font(.system(size: 64, weight: .semibold))
                        .foregroundStyle(AppTheme.accent)
                        .rotation3DEffect(
                            .degrees(reduceMotion ? 0 : (float ? 10 : -10)),
                            axis: (x: 0.3, y: 1, z: 0),
                            perspective: 0.55
                        )
                        .offset(y: reduceMotion ? 0 : (float ? -8 : 8))
                }

                VStack(spacing: 12) {
                    Text(pages[page].title)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(AppTheme.ink)
                        .tracking(-0.8)
                        .multilineTextAlignment(.center)
                    Text(pages[page].body)
                        .font(.body)
                        .foregroundStyle(AppTheme.secondaryText)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 320)
                }
                .padding(.horizontal, 28)
                .id(page)
                .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                        removal: .move(edge: .leading).combined(with: .opacity)))

                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { i in
                        Capsule()
                            .fill(i == page ? AppTheme.accent : AppTheme.secondaryText.opacity(0.25))
                            .frame(width: i == page ? 22 : 8, height: 8)
                    }
                }

                Spacer()

                VStack(spacing: 12) {
                    Button {
                        if page < pages.count - 1 {
                            withAnimation(AppTheme.listSpring) { page += 1 }
                        } else {
                            store.completeOnboarding()
                        }
                    } label: {
                        Text(page < pages.count - 1 ? "Continue" : "Start shopping")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(AppTheme.accent, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .foregroundStyle(.white)
                            .shadow(color: AppTheme.accent.opacity(0.35), radius: 16, y: 8)
                    }

                    if page < pages.count - 1 {
                        Button("Skip") { store.completeOnboarding() }
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppTheme.secondaryText)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(AppTheme.floatSpring) { float = true }
        }
    }
}
