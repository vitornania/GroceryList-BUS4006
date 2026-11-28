// GroceryItemRow.swift
// Row presentation for active and completed items.

import SwiftUI

struct GroceryItemRow: View {
    let item: GroceryItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                .font(.title3)
                .foregroundStyle(item.isCompleted ? AppTheme.accent : AppTheme.secondaryText)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.body.weight(.medium))
                    .strikethrough(item.isCompleted, color: AppTheme.secondaryText)
                    .foregroundStyle(item.isCompleted ? AppTheme.secondaryText : .primary)

                if item.quantity > 1 {
                    Text("Qty \(item.quantity)")
                        .font(.subheadline)
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }

            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityHint(item.isCompleted ? "Double tap to mark as not completed" : "Double tap to mark as completed")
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
