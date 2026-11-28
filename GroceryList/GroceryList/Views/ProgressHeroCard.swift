// ProgressHeroCard.swift
// 21st-inspired progress header + taste glass + interactive 3D tilt.

import SwiftUI

struct ProgressHeroCard: View {
    let outstanding: Int
    let completed: Int
    let total: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var drag: CGSize = .zero

    private var progress: Double {
        guard total > 0 else { return 0 }
        return Double(completed) / Double(total)
    }

    private var tiltX: Double { reduceMotion ? 0 : Double(-drag.height / 18) }
    private var tiltY: Double { reduceMotion ? 0 : Double(drag.width / 18) }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .center, spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(AppTheme.accent.opacity(0.14))
                        .frame(width: 48, height: 48)
                    Image(systemName: "basket.fill")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(AppTheme.accent)
                        .symbolEffect(.bounce, value: outstanding)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Shopping run")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.secondaryText)
                        .tracking(0.4)
                        .textCase(.uppercase)
                    Text(outstanding == 0 ? "All clear" : "\(outstanding) left to grab")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(AppTheme.ink)
                        .tracking(-0.4)
                        .contentTransition(.numericText())
                }

                Spacer(minLength: 0)

                Text("\(completed)/\(total)")
                    .font(.subheadline.monospacedDigit().weight(.bold))
                    .foregroundStyle(AppTheme.accent)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(AppTheme.accentSoft, in: Capsule())
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Progress")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppTheme.secondaryText)
                    Spacer()
                    Text("\(Int((progress * 100).rounded()))%")
                        .font(.caption.monospacedDigit().weight(.semibold))
                        .foregroundStyle(AppTheme.secondaryText)
                        .contentTransition(.numericText())
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(AppTheme.secondaryText.opacity(0.12))
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [AppTheme.accent, Color(hex: 0x34D399)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: max(8, geo.size.width * progress))
                            .shadow(color: AppTheme.accent.opacity(0.35), radius: 8, y: 2)
                    }
                }
                .frame(height: 10)
                .animation(reduceMotion ? .easeOut(duration: 0.2) : AppTheme.listSpring, value: progress)
            }
        }
        .padding(22)
        .background {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 28, style: .continuous)
                        .strokeBorder(
                            LinearGradient(
                                colors: [Color.white.opacity(0.55), Color.white.opacity(0.12)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: Color.black.opacity(0.06), radius: 28, y: 14)
        }
        .rotation3DEffect(.degrees(tiltX), axis: (x: 1, y: 0, z: 0), perspective: 0.65)
        .rotation3DEffect(.degrees(tiltY), axis: (x: 0, y: 1, z: 0), perspective: 0.65)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    guard !reduceMotion else { return }
                    drag = value.translation
                }
                .onEnded { _ in
                    withAnimation(AppTheme.flipSpring) { drag = .zero }
                }
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(outstanding) outstanding of \(total) items, \(Int(progress * 100)) percent complete")
    }
}
