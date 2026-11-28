// ContentView.swift
// Main list: category sections, completed section, clear actions, empty state.

import SwiftUI

struct ContentView: View {
    @Environment(GroceryStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var sheetMode: AddEditItemView.Mode?
    @State private var isShowingClearCompletedConfirm = false
    @State private var isShowingClearAllConfirm = false

    var body: some View {
        NavigationStack {
            Group {
                if store.isEmpty {
                    EmptyStateView()
                } else {
                    listContent
                }
            }
            .background(AppTheme.canvas.ignoresSafeArea())
            .navigationTitle("GroceryList")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        sheetMode = .add
                    } label: {
                        Image(systemName: "plus")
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
                    }
                    .accessibilityLabel("List actions")
                }
            }
            .sheet(item: $sheetMode) { mode in
                AddEditItemView(mode: mode)
            }
            .confirmationDialog(
                "Clear completed items?",
                isPresented: $isShowingClearCompletedConfirm,
                titleVisibility: .visible
            ) {
                Button("Clear Completed", role: .destructive) {
                    store.clearCompleted()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Completed items will be removed. Outstanding items stay on your list.")
            }
            .confirmationDialog(
                "Clear the entire list?",
                isPresented: $isShowingClearAllConfirm,
                titleVisibility: .visible
            ) {
                Button("Clear All", role: .destructive) {
                    store.clearAll()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This removes every grocery item. This cannot be undone.")
            }
        }
    }

    private var listContent: some View {
        List {
            if store.outstandingCount > 0 {
                Section {
                    HStack {
                        Text("Outstanding")
                        Spacer()
                        Text("\(store.outstandingCount)")
                            .font(.body.monospacedDigit().weight(.semibold))
                            .foregroundStyle(AppTheme.accent)
                            .accessibilityLabel("\(store.outstandingCount) outstanding items")
                    }
                }
            }

            ForEach(store.activeSections, id: \.category) { section in
                Section(section.category.rawValue) {
                    ForEach(section.items) { item in
                        GroceryItemRow(item: item)
                            .onTapGesture { store.toggleCompletion(id: item.id) }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    store.deleteItem(id: item.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                Button {
                                    sheetMode = .edit(item)
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(AppTheme.accent)
                            }
                    }
                }
            }

            if !store.completedItems.isEmpty {
                Section("Completed") {
                    ForEach(store.completedItems) { item in
                        GroceryItemRow(item: item)
                            .onTapGesture { store.toggleCompletion(id: item.id) }
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    store.deleteItem(id: item.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                Button {
                                    sheetMode = .edit(item)
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(AppTheme.accent)
                            }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .animation(reduceMotion ? nil : AppTheme.listSpring, value: store.items)
    }
}

// MARK: - Sheet binding helper

extension AddEditItemView.Mode: Identifiable {
    var id: String {
        switch self {
        case .add:
            return "add"
        case .edit(let item):
            return item.id.uuidString
        }
    }
}

#Preview {
    ContentView()
        .environment(GroceryStore(loadFromDisk: false))
}
