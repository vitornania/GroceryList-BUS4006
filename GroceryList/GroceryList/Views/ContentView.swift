// ContentView.swift
// Main list with taste polish: ambient canvas, outstanding glass chip, 3D row flips.

import SwiftUI

struct ContentView: View {
    @Environment(GroceryStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var sheetMode: AddEditItemView.Mode?
    @State private var isShowingClearCompletedConfirm = false
    @State private var isShowingClearAllConfirm = false
    @Namespace private var listNamespace

    var body: some View {
        NavigationStack {
            ZStack {
                AmbientBackground()

                Group {
                    if store.isEmpty {
                        EmptyStateView()
                            .transition(.opacity.combined(with: .scale(scale: 0.96)))
                    } else {
                        listContent
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
            }
            .navigationTitle("GroceryList")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        sheetMode = .add
                    } label: {
                        Image(systemName: "plus")
                            .font(.body.weight(.semibold))
                            .frame(width: 28, height: 28)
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
            Section {
                outstandingChip
                    .listRowInsets(EdgeInsets(top: 10, leading: 16, bottom: 10, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
            }

            ForEach(store.activeSections, id: \.category) { section in
                Section {
                    ForEach(Array(section.items.enumerated()), id: \.element.id) { index, item in
                        GroceryItemRow(item: item) {
                            store.toggleCompletion(id: item.id)
                        }
                        .matchedGeometryEffect(id: item.id, in: listNamespace)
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
                        .listRowBackground(rowBackground)
                        .transition(rowTransition(index: index))
                    }
                } header: {
                    sectionHeader(section.category)
                }
            }

            if !store.completedItems.isEmpty {
                Section {
                    ForEach(store.completedItems) { item in
                        GroceryItemRow(item: item) {
                            store.toggleCompletion(id: item.id)
                        }
                        .matchedGeometryEffect(id: item.id, in: listNamespace)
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
                        .listRowBackground(rowBackground.opacity(0.72))
                    }
                } header: {
                    Label("Completed", systemImage: "checkmark.seal.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppTheme.secondaryText)
                        .textCase(nil)
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .animation(reduceMotion ? nil : AppTheme.listSpring, value: store.items)
    }

    private var outstandingChip: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(AppTheme.accent.opacity(0.16))
                    .frame(width: 42, height: 42)
                Image(systemName: "bag.fill")
                    .foregroundStyle(AppTheme.accent)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Outstanding")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(AppTheme.secondaryText)
                Text(store.outstandingCount == 1 ? "1 item left" : "\(store.outstandingCount) items left")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(AppTheme.ink)
                    .contentTransition(.numericText())
            }

            Spacer(minLength: 0)

            Text("\(store.outstandingCount)")
                .font(.title2.monospacedDigit().weight(.bold))
                .foregroundStyle(AppTheme.accent)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(AppTheme.accentSoft, in: Capsule())
                .accessibilityHidden(true)
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
                )
                .shadow(color: AppTheme.accent.opacity(0.08), radius: 16, y: 8)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(store.outstandingCount) outstanding items")
    }

    private func sectionHeader(_ category: GroceryCategory) -> some View {
        HStack(spacing: 8) {
            Image(systemName: category.symbolName)
                .foregroundStyle(AppTheme.categoryTint(category))
            Text(category.rawValue)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppTheme.ink)
        }
        .textCase(nil)
        .padding(.top, 4)
    }

    private var rowBackground: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(AppTheme.surface.opacity(0.92))
            .shadow(color: Color.black.opacity(0.04), radius: 8, y: 3)
            .padding(.vertical, 2)
    }

    private func rowTransition(index: Int) -> AnyTransition {
        if reduceMotion {
            return .opacity
        }
        return .asymmetric(
            insertion: .opacity
                .combined(with: .scale(scale: 0.96))
                .combined(with: .offset(y: 12 + CGFloat(min(index, 4)) * 4)),
            removal: .opacity.combined(with: .scale(scale: 0.94))
        )
    }
}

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
