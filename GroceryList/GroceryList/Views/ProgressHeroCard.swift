import SwiftUI

struct ProgressHeroCard: View {
    let listName: String
    let outstanding: Int
    let completed: Int
    let total: Int
    var isTripMode: Bool
    var onToggleTrip: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drag: CGSize = .zero

    private var progress: Double {
        guard total > 0 else { return 0 }
        return Double(completed) / Double(total)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(listName.uppercased())
                        .font(.caption.weight(.bold))
                        .foregroundStyle(AppTheme.secondaryText)
                        .tracking(1.1)
                    Text(outstanding == 0 && total > 0 ? "Trip complete" : "\(outstanding) left to grab")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(AppTheme.ink)
                        .tracking(-0.6)
                        .contentTransition(.numericText())
                }
                Spacer()
                Button(action: onToggleTrip) {
                    Label(isTripMode ? "Exit trip" : "Trip mode", systemImage: isTripMode ? "xmark.circle.fill" : "figure.walk.circle.fill")
                        .font(.caption.weight(.bold))
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(AppTheme.accentSoft, in: Capsule())
                        .foregroundStyle(AppTheme.accent)
                }
                .buttonStyle(.plain)
            }

            ZStack {
                Circle()
                    .stroke(AppTheme.secondaryText.opacity(0.12), lineWidth: 12)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(
                        AngularGradient(
                            colors: [AppTheme.accent, AppTheme.accentGlow, AppTheme.accent],
                            center: .center
                        ),
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .shadow(color: AppTheme.accent.opacity(0.35), radius: 8)
                    .animation(AppTheme.listSpring, value: progress)

                VStack(spacing: 2) {
                    Text("\(Int((progress * 100).rounded()))%")
                        .font(.title.monospacedDigit().weight(.bold))
                        .foregroundStyle(AppTheme.ink)
                        .contentTransition(.numericText())
                    Text("\(completed)/\(total)")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
            .frame(height: 148)
            .frame(maxWidth: .infinity)
        }
        .padding(22)
        .background { PremiumCardBackground(radius: AppTheme.heroRadius) }
        .rotation3DEffect(.degrees(reduceMotion ? 0 : Double(-drag.height / 24)), axis: (x: 1, y: 0, z: 0), perspective: 0.7)
        .rotation3DEffect(.degrees(reduceMotion ? 0 : Double(drag.width / 24)), axis: (x: 0, y: 1, z: 0), perspective: 0.7)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    guard !reduceMotion else { return }
                    drag = CGSize(width: value.translation.width / 3, height: value.translation.height / 3)
                }
                .onEnded { _ in
                    withAnimation(AppTheme.flipSpring) { drag = .zero }
                }
        )
    }
}
