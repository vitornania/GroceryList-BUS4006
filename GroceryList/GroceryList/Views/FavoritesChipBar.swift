import SwiftUI

struct FavoritesChipBar: View {
    @Environment(GroceryStore.self) private var store

    var body: some View {
        if !store.topFrequents.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("Quick add")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(AppTheme.secondaryText)
                    .tracking(0.6)
                    .textCase(.uppercase)
                    .padding(.horizontal, 24)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(store.topFrequents) { frequent in
                            Button {
                                store.quickAddFrequent(frequent)
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: frequent.category.symbolName)
                                        .font(.caption.weight(.bold))
                                    Text(frequent.name)
                                        .font(.subheadline.weight(.semibold))
                                    if frequent.defaultQuantity > 1 {
                                        Text("×\(frequent.defaultQuantity)")
                                            .font(.caption2.monospacedDigit().weight(.bold))
                                            .opacity(0.7)
                                    }
                                }
                                .foregroundStyle(AppTheme.categoryTint(frequent.category))
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                .background(
                                    Capsule()
                                        .fill(AppTheme.surface.opacity(0.92))
                                        .shadow(color: .black.opacity(0.05), radius: 10, y: 4)
                                )
                                .overlay(
                                    Capsule()
                                        .strokeBorder(AppTheme.categoryTint(frequent.category).opacity(0.25), lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }
}
