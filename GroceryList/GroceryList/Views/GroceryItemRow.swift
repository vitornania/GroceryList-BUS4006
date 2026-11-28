// GroceryItemRow.swift
// 21st checkbox-todo patterns → SwiftUI: animated strike, spring layout, 3D check.

import SwiftUI
import UIKit

struct GroceryItemRow: View {
    let item: GroceryItem
    var index: Int = 0
    var onToggle: () -> Void = {}
    var onEdit: () -> Void = {}
    var onDelete: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var flip: Double = 0
    @State private var press = false
    @State private var appeared = false

    var body: some View {
        HStack(spacing: 14) {
            checkControl

            VStack(alignment: .leading, spacing: 6) {
                ZStack(alignment: .leading) {
                    Text(item.name)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(item.isCompleted ? AppTheme.secondaryText.opacity(0.7) : AppTheme.ink)
                        .tracking(-0.2)

                    // Animated strike (Motion-style width tween)
                    GeometryReader { geo in
                        Rectangle()
                            .fill(AppTheme.secondaryText.opacity(0.55))
                            .frame(width: item.isCompleted ? geo.size.width : 0, height: 1.5)
                            .position(x: (item.isCompleted ? geo.size.width : 0) / 2, y: geo.size.height / 2)
                            .animation(reduceMotion ? .easeOut(duration: 0.2) : .easeInOut(duration: 0.28), value: item.isCompleted)
                    }
                    .allowsHitTesting(false)
                }
                .frame(height: 22)

                HStack(spacing: 8) {
                    Label(item.category.rawValue, systemImage: item.category.symbolName)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppTheme.categoryTint(item.category))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(AppTheme.categoryTint(item.category).opacity(0.12), in: Capsule())

                    if item.quantity > 1 {
                        Text("×\(item.quantity)")
                            .font(.caption.monospacedDigit().weight(.bold))
                            .foregroundStyle(AppTheme.secondaryText)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(AppTheme.secondaryText.opacity(0.10), in: Capsule())
                    }
                }
            }

            Spacer(minLength: 0)

            Menu {
                Button("Edit", systemImage: "pencil") { onEdit() }
                Button("Delete", systemImage: "trash", role: .destructive) { onDelete() }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(AppTheme.secondaryText)
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(cardBackground)
        .scaleEffect(press ? 0.975 : 1)
        .opacity(item.isCompleted ? 0.72 : 1)
        .offset(y: appeared ? 0 : 18)
        .opacity(appeared ? 1 : 0)
        .rotation3DEffect(
            .degrees(appeared ? 0 : 12),
            axis: (x: 1, y: 0.15, z: 0),
            perspective: 0.55
        )
        .onAppear {
            let delay = reduceMotion ? 0 : Double(min(index, 8)) * 0.05
            withAnimation(reduceMotion ? .easeOut(duration: 0.2) : AppTheme.listSpring.delay(delay)) {
                appeared = true
            }
        }
        .onTapGesture { flipThenToggle() }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in press = true }
                .onEnded { _ in press = false }
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { flipThenToggle() }
    }

    private var checkControl: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(item.isCompleted ? AppTheme.accent : AppTheme.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(item.isCompleted ? AppTheme.accent : AppTheme.secondaryText.opacity(0.28), lineWidth: 1.5)
                )
                .frame(width: 28, height: 28)
                .shadow(color: item.isCompleted ? AppTheme.accent.opacity(0.35) : .clear, radius: 8, y: 2)

            Image(systemName: "checkmark")
                .font(.caption.weight(.bold))
                .foregroundStyle(.white)
                .opacity(item.isCompleted ? 1 : 0)
                .scaleEffect(item.isCompleted ? 1 : 0.4)
                .symbolEffect(.bounce, value: item.isCompleted)
        }
        .rotation3DEffect(.degrees(flip), axis: (x: 0, y: 1, z: 0), perspective: 0.7)
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: 22, style: .continuous)
            .fill(AppTheme.surface.opacity(0.94))
            .overlay(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.5), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 20, y: 10)
    }

    private func flipThenToggle() {
        if reduceMotion {
            onToggle()
            return
        }
        withAnimation(AppTheme.flipSpring) { flip = 95 }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
            onToggle()
            flip = -95
            withAnimation(AppTheme.flipSpring) { flip = 0 }
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        }
    }

    private var accessibilityLabel: String {
        var parts = [item.name, item.category.rawValue]
        if item.quantity > 1 { parts.append("quantity \(item.quantity)") }
        parts.append(item.isCompleted ? "completed" : "outstanding")
        return parts.joined(separator: ", ")
    }
}
