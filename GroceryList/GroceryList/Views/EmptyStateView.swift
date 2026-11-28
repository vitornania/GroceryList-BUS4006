// EmptyStateView.swift
// Taste + 21st.dev empty-state composition, translated to SwiftUI (no React).

import SwiftUI

struct EmptyStateView: View {
    var body: some View {
        ContentUnavailableView {
            Label("Your list is empty", systemImage: "cart")
        } description: {
            Text("Tap + to add your first grocery item.")
                .foregroundStyle(AppTheme.secondaryText)
        }
        .symbolRenderingMode(.hierarchical)
        .foregroundStyle(AppTheme.accent)
    }
}
