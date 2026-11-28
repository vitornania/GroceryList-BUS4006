// ContentView.swift
// Custom ScrollView card layout (taste surfaces + 21st progress list patterns).

import SwiftUI

struct ContentView: View {
    @Environment(GroceryStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var sheetMode: AddEditItemView.Mode?
    @State private var isShowingClearCompletedConfirm = false
    @State private var isShowingClearAllConfirm = false

    private var totalCount: Int { store.items.count }
    private var completedCount: Int { store.items.filter(\.isCompleted).count }

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()

                if store.isEmpty {
                    EmptyStateView()
                } else {
                    scrollBody
                }
            }
            .navigationTitle("GroceryList")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        sheetMode = .add
                    } label: {
                        Image(systemName: "plus")
                            .font(.body.weight(.bold))
                    }
                    .accessibilityLabel("Add grocery item")
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Clear Completed", role: .destructive) {
                            isShowingClearCompletedConfirm = true
                        }
                        .disabled(!store.hasCompletedItems)

                        Button("Clear All", role: .destructive) {
                            isShowingClearAllConfirm = true
                        }
                        .disabled(store.isEmpty)
                    } label: {
                        Image(systemName: "ellipsis.circle")
                            .font(.body.weight(.semibold))
                    }
                    .accessibilityLabel("List actions")
                }
            }
            .sheet(item: $sheetMode) { mode in
                AddEditItemView(mode: mode)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                    .presentationCornerRadius(28)
            }
            .confirmationDialog(
                "Clear completed items?",
                isPresented: $isShowingClearCompletedConfirm,
                titleVisibility: .visible
            ) {
                Button("Clear Completed", role: .destructive) { store.clearCompleted() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Completed items will be removed. Outstanding items stay on your list.")
            }
            .confirmationDialog(
                "Clear the entire list?",
                isPresented: $isShowingClearAllConfirm,
                titleVisibility: .visible
            ) {
                Button("Clear All", role: .destructive) { store.clearAll() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This removes every grocery item. This cannot be undone.")
            }
        }
    }

    private var scrollBody: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                ProgressHeroCard(
                    outstanding: store.outstandingCount,
                    completed: completedCount,
                    total: totalCount
                )
                .padding(.horizontal, 20)
                .padding(.top, 8)

                ForEach(store.activeSections, id: \.category) { section in
                    categoryBlock(section.category, items: section.items)
                }

                if !store.completedItems.isEmpty {
                    completedBlock
                }
            }
            .padding(.bottom, 36)
        }
        .scrollIndicators(.hidden)
        .animation(reduceMotion ? nil : AppTheme.listSpring, value: store.items.map(\.id))
    }

    private func categoryBlock(_ category: GroceryCategory, items: [GroceryItem]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: category.symbolName)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(AppTheme.categoryTint(category))
                    .frame(width: 28, height: 28)
                    .background(
                        AppTheme.categoryTint(category).opacity(0.14),
                        in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                    )

                Text(category.rawValue)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AppTheme.ink)
                    .tracking(-0.3)

                Spacer()

                Text("\(items.count)")
                    .font(.caption.monospacedDigit().weight(.bold))
                    .foregroundStyle(AppTheme.secondaryText)
            }
            .padding(.horizontal, 24)

            VStack(spacing: 10) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    GroceryItemRow(
                        item: item,
                        index: index,
                        onToggle: { store.toggleCompletion(id: item.id) },
                        onEdit: { sheetMode = .edit(item) },
                        onDelete: { store.deleteItem(id: item.id) }
                    )
                    .contextMenu {
                        Button("Edit", systemImage: "pencil") { sheetMode = .edit(item) }
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            store.deleteItem(id: item.id)
                        }
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private var completedBlock: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundStyle(AppTheme.accent)
                Text("Completed")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(AppTheme.ink)
                Spacer()
                Button("Clear") { isShowingClearCompletedConfirm = true }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppTheme.danger)
            }
            .padding(.horizontal, 24)

            VStack(spacing: 10) {
                ForEach(Array(store.completedItems.enumerated()), id: \.element.id) { index, item in
                    GroceryItemRow(
                        item: item,
                        index: index,
                        onToggle: { store.toggleCompletion(id: item.id) },
                        onEdit: { sheetMode = .edit(item) },
                        onDelete: { store.deleteItem(id: item.id) }
                    )
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.top, 8)
    }
}

extension AddEditItemView.Mode: Identifiable {
    var id: String {
        switch self {
        case .add: return "add"
        case .edit(let item): return item.id.uuidString
        }
    }
}

#Preview {
    ContentView()
        .environment(GroceryStore(loadFromDisk: false))
}
