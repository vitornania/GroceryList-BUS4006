// GroceryItemRow.swift
// Taste row + 3D flip on completion (transform/opacity only).

import SwiftUI

struct GroceryItemRow: View {
    let item: GroceryItem
    var onToggle: () -> Void = {}

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var flipDegrees: Double = 0
    @State private var isPressed = false

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(item.isCompleted ? AppTheme.accent.opacity(0.16) : AppTheme.secondaryText.opacity(0.08))
                    .frame(width: 36, height: 36)

                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(item.isCompleted ? AppTheme.accent : AppTheme.secondaryText)
                    .symbolEffect(.bounce, value: item.isCompleted)
                    .accessibilityHidden(true)
            }
            .rotation3DEffect(
                .degrees(flipDegrees),
                axis: (x: 0, y: 1, z: 0),
                perspective: 0.6
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.body.weight(.semibold))
                    .strikethrough(item.isCompleted, color: AppTheme.secondaryText)
                    .foregroundStyle(item.isCompleted ? AppTheme.secondaryText : AppTheme.ink)

                HStack(spacing: 8) {
                    Label(item.category.rawValue, systemImage: item.category.symbolName)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(AppTheme.categoryTint(item.category).opacity(0.9))
                        .labelStyle(.titleAndIcon)

                    if item.quantity > 1 {
                        Text("Qty \(item.quantity)")
                            .font(.caption.monospacedDigit().weight(.medium))
                            .foregroundStyle(AppTheme.secondaryText)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(AppTheme.secondaryText.opacity(0.10), in: Capsule())
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .scaleEffect(isPressed ? 0.98 : 1)
        .opacity(item.isCompleted ? 0.78 : 1)
        .animation(reduceMotion ? .easeOut(duration: 0.15) : AppTheme.listSpring, value: isPressed)
        .animation(reduceMotion ? .easeOut(duration: 0.2) : AppTheme.listSpring, value: item.isCompleted)
        .onTapGesture {
            triggerFlipThenToggle()
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint(item.isCompleted ? "Double tap to mark as not completed" : "Double tap to mark as completed")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { triggerFlipThenToggle() }
    }

    private func triggerFlipThenToggle() {
        if reduceMotion {
            onToggle()
            return
        }
        withAnimation(AppTheme.flipSpring) {
            flipDegrees = 90
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) {
            onToggle()
            flipDegrees = -90
            withAnimation(AppTheme.flipSpring) {
                flipDegrees = 0
            }
        }
    }

    private var accessibilityLabel: String {
        var parts = [item.name, item.category.rawValue]
        if item.quantity > 1 {
            parts.append("quantity \(item.quantity)")
        }
        parts.append(item.isCompleted ? "completed" : "outstanding")
        return parts.joined(separator: ", ")
    }
}
