// GroceryStore.swift
// Full app state: multi-list, search, frequents, trip mode, undo, share text.

import Foundation
import Observation
import SwiftUI
import UIKit

struct UndoPayload: Equatable {
    enum Kind: Equatable {
        case restoreItems([GroceryItem])
        case restoreLists([ShoppingList], activeId: UUID)
    }

    var message: String
    var kind: Kind
}

@Observable
final class GroceryStore {
    var lists: [ShoppingList] = []
    var activeListId: UUID = UUID()
    var hasSeenOnboarding: Bool = false
    var lastCategory: GroceryCategory = .produce
    var frequents: [FrequentItem] = []
    var isTripMode: Bool = false
    var searchQuery: String = ""
    var sortByAisle: Bool = true
    var preferredMarket: PreferredMarket?
    var undoPayload: UndoPayload?

    init(loadFromDisk: Bool = true) {
        if loadFromDisk {
            let snapshot = GroceryPersistence.load()
            apply(snapshot)
        } else {
            let fresh = AppSnapshot.fresh()
            apply(fresh)
        }
    }

    // MARK: - Derived

    var activeList: ShoppingList {
        lists.first(where: { $0.id == activeListId }) ?? lists[0]
    }

    var items: [GroceryItem] { activeList.items }

    var filteredItems: [GroceryItem] {
        let q = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return items }
        return items.filter {
            $0.name.localizedCaseInsensitiveContains(q)
                || $0.notes.localizedCaseInsensitiveContains(q)
                || $0.category.rawValue.localizedCaseInsensitiveContains(q)
        }
    }

    var outstandingCount: Int { items.filter { !$0.isCompleted }.count }
    var completedCount: Int { items.filter(\.isCompleted).count }
    var hasCompletedItems: Bool { items.contains { $0.isCompleted } }
    var isEmpty: Bool { items.isEmpty }
    var totalCount: Int { items.count }

    var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(completedCount) / Double(totalCount)
    }

    var activeSections: [(category: GroceryCategory, items: [GroceryItem])] {
        let active = filteredItems.filter { !$0.isCompleted }
        return GroceryCategory.allCases.compactMap { category in
            let grouped = active.filter { $0.category == category }.sorted(by: itemSort)
            guard !grouped.isEmpty else { return nil }
            return (category, grouped)
        }
    }

    var completedItems: [GroceryItem] {
        filteredItems.filter(\.isCompleted).sorted(by: itemSort)
    }

    private func itemSort(_ a: GroceryItem, _ b: GroceryItem) -> Bool {
        if sortByAisle {
            if a.isFavorite != b.isFavorite { return a.isFavorite && !b.isFavorite }
            return a.name.localizedCaseInsensitiveCompare(b.name) == .orderedAscending
        }
        return a.sortOrder < b.sortOrder
    }

    var topFrequents: [FrequentItem] {
        frequents.sorted {
            if $0.useCount == $1.useCount { return $0.lastUsedAt > $1.lastUsedAt }
            return $0.useCount > $1.useCount
        }
        .prefix(8)
        .map { $0 }
    }

    var shareText: String {
        var lines: [String] = ["🛒 \(activeList.name)", ""]
        for category in GroceryCategory.allCases {
            let group = items.filter { $0.category == category }
            guard !group.isEmpty else { continue }
            lines.append(category.rawValue.uppercased())
            for item in group {
                let mark = item.isCompleted ? "✓" : "○"
                let qty = item.quantity > 1 ? " ×\(item.quantity)" : ""
                let note = item.notes.isEmpty ? "" : " — \(item.notes)"
                lines.append("\(mark) \(item.name)\(qty)\(note)")
            }
            lines.append("")
        }
        return lines.joined(separator: "\n")
    }

    // MARK: - Onboarding / mode

    func completeOnboarding() {
        hasSeenOnboarding = true
        persist()
    }

    func setTripMode(_ enabled: Bool) {
        withAnimation(AppTheme.listSpring) { isTripMode = enabled }
        haptic(.medium)
        persist()
    }

    func setSortByAisle(_ enabled: Bool) {
        withAnimation(AppTheme.listSpring) { sortByAisle = enabled }
        persist()
    }

    func setPreferredMarket(_ market: PreferredMarket?) {
        withAnimation(AppTheme.listSpring) { preferredMarket = market }
        haptic(.light)
        persist()
    }

    /// Expand a recipe into the active list (skips exact name matches that already exist outstanding).
    func addRecipe(_ recipe: Recipe) {
        guard let listIndex = activeListIndex() else { return }
        var order = (lists[listIndex].items.map(\.sortOrder).max() ?? 0) + 1
        let existingNames = Set(
            lists[listIndex].items
                .filter { !$0.isCompleted }
                .map { $0.name.lowercased() }
        )
        var added = 0
        withAnimation(AppTheme.listSpring) {
            for ingredient in recipe.ingredients {
                if existingNames.contains(ingredient.name.lowercased()) { continue }
                let item = GroceryItem(
                    name: ingredient.name,
                    category: ingredient.category,
                    quantity: ingredient.quantity,
                    notes: ingredient.notes.isEmpty ? "From \(recipe.title)" : ingredient.notes,
                    sortOrder: order,
                    lastUsedAt: Date()
                )
                lists[listIndex].items.append(item)
                recordFrequent(from: item)
                order += 1
                added += 1
            }
        }
        if added > 0 {
            haptic(.medium)
            persist()
        }
    }

    func addSuggestedProduct(name: String, category: GroceryCategory) {
        addItem(name: name, category: category, quantity: 1, notes: "Scanned")
    }

    // MARK: - Lists

    func selectList(_ id: UUID) {
        guard lists.contains(where: { $0.id == id }) else { return }
        withAnimation(AppTheme.listSpring) {
            activeListId = id
            searchQuery = ""
        }
        persist()
    }

    func addList(named name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let list = ShoppingList(name: trimmed)
        withAnimation(AppTheme.listSpring) {
            lists.append(list)
            activeListId = list.id
        }
        persist()
    }

    func renameList(id: UUID, to name: String) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let i = lists.firstIndex(where: { $0.id == id }) else { return }
        lists[i].name = trimmed
        persist()
    }

    func deleteList(id: UUID) {
        guard lists.count > 1 else { return }
        let previous = lists
        let previousActive = activeListId
        withAnimation(AppTheme.listSpring) {
            lists.removeAll { $0.id == id }
            if activeListId == id {
                activeListId = lists[0].id
            }
        }
        pushUndo(UndoPayload(message: "List deleted", kind: .restoreLists(previous, activeId: previousActive)))
        persist()
    }

    // MARK: - Items

    func addItem(
        name: String,
        category: GroceryCategory,
        quantity: Int,
        notes: String = "",
        isFavorite: Bool = false
    ) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let listIndex = activeListIndex() else { return }
        lastCategory = category
        let order = (lists[listIndex].items.map(\.sortOrder).max() ?? 0) + 1
        let item = GroceryItem(
            name: trimmed,
            category: category,
            quantity: quantity,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            isFavorite: isFavorite,
            sortOrder: order,
            lastUsedAt: Date()
        )
        withAnimation(AppTheme.listSpring) {
            lists[listIndex].items.append(item)
        }
        recordFrequent(from: item)
        haptic(.light)
        persist()
    }

    func quickAddFrequent(_ frequent: FrequentItem) {
        addItem(
            name: frequent.name,
            category: frequent.category,
            quantity: frequent.defaultQuantity,
            isFavorite: true
        )
    }

    func updateItem(_ item: GroceryItem) {
        guard let listIndex = activeListIndex(),
              let index = lists[listIndex].items.firstIndex(where: { $0.id == item.id }) else { return }
        var updated = item
        updated.name = item.name.trimmingCharacters(in: .whitespacesAndNewlines)
        updated.notes = item.notes.trimmingCharacters(in: .whitespacesAndNewlines)
        updated.quantity = max(1, item.quantity)
        guard !updated.name.isEmpty else { return }
        lastCategory = updated.category
        withAnimation(AppTheme.listSpring) {
            lists[listIndex].items[index] = updated
        }
        if updated.isFavorite { recordFrequent(from: updated) }
        persist()
    }

    func deleteItem(id: UUID) {
        guard let listIndex = activeListIndex(),
              let item = lists[listIndex].items.first(where: { $0.id == id }) else { return }
        withAnimation(AppTheme.listSpring) {
            lists[listIndex].items.removeAll { $0.id == id }
        }
        pushUndo(UndoPayload(message: "“\(item.name)” deleted", kind: .restoreItems([item])))
        haptic(.rigid)
        persist()
    }

    func toggleCompletion(id: UUID) {
        guard let listIndex = activeListIndex(),
              let index = lists[listIndex].items.firstIndex(where: { $0.id == id }) else { return }
        withAnimation(AppTheme.listSpring) {
            lists[listIndex].items[index].isCompleted.toggle()
            lists[listIndex].items[index].lastUsedAt = Date()
        }
        haptic(.soft)
        persist()
    }

    func toggleFavorite(id: UUID) {
        guard let listIndex = activeListIndex(),
              let index = lists[listIndex].items.firstIndex(where: { $0.id == id }) else { return }
        lists[listIndex].items[index].isFavorite.toggle()
        if lists[listIndex].items[index].isFavorite {
            recordFrequent(from: lists[listIndex].items[index])
        }
        persist()
    }

    func moveItem(id: UUID, direction: Int) {
        guard let listIndex = activeListIndex() else { return }
        var items = lists[listIndex].items.sorted { $0.sortOrder < $1.sortOrder }
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        let newIndex = index + direction
        guard items.indices.contains(newIndex) else { return }
        items.swapAt(index, newIndex)
        for i in items.indices { items[i].sortOrder = i }
        withAnimation(AppTheme.listSpring) {
            lists[listIndex].items = items
        }
        persist()
    }

    func clearCompleted() {
        guard let listIndex = activeListIndex() else { return }
        let removed = lists[listIndex].items.filter(\.isCompleted)
        guard !removed.isEmpty else { return }
        withAnimation(AppTheme.listSpring) {
            lists[listIndex].items.removeAll { $0.isCompleted }
        }
        pushUndo(UndoPayload(message: "Cleared completed", kind: .restoreItems(removed)))
        haptic(.medium)
        persist()
    }

    func clearAll() {
        guard let listIndex = activeListIndex() else { return }
        let removed = lists[listIndex].items
        guard !removed.isEmpty else { return }
        withAnimation(AppTheme.listSpring) {
            lists[listIndex].items.removeAll()
        }
        pushUndo(UndoPayload(message: "List cleared", kind: .restoreItems(removed)))
        haptic(.heavy)
        persist()
    }

    func performUndo() {
        guard let payload = undoPayload else { return }
        switch payload.kind {
        case .restoreItems(let items):
            guard let listIndex = activeListIndex() else { return }
            withAnimation(AppTheme.listSpring) {
                lists[listIndex].items.append(contentsOf: items)
            }
        case .restoreLists(let lists, let activeId):
            withAnimation(AppTheme.listSpring) {
                self.lists = lists
                self.activeListId = activeId
            }
        }
        undoPayload = nil
        persist()
    }

    func dismissUndo() { undoPayload = nil }

    // MARK: - Private

    private func activeListIndex() -> Int? {
        lists.firstIndex(where: { $0.id == activeListId })
    }

    private func apply(_ snapshot: AppSnapshot) {
        lists = snapshot.lists.isEmpty ? [ShoppingList(name: "My List")] : snapshot.lists
        activeListId = lists.contains(where: { $0.id == snapshot.activeListId })
            ? snapshot.activeListId
            : lists[0].id
        hasSeenOnboarding = snapshot.hasSeenOnboarding
        lastCategory = snapshot.lastCategory
        frequents = snapshot.frequents
        isTripMode = snapshot.isTripMode
        sortByAisle = snapshot.sortByAisle
        preferredMarket = snapshot.preferredMarket
    }

    private func snapshot() -> AppSnapshot {
        AppSnapshot(
            schemaVersion: AppSnapshot.currentSchema,
            lists: lists,
            activeListId: activeListId,
            hasSeenOnboarding: hasSeenOnboarding,
            lastCategory: lastCategory,
            frequents: frequents,
            isTripMode: isTripMode,
            sortByAisle: sortByAisle,
            preferredMarket: preferredMarket
        )
    }

    private func persist() {
        GroceryPersistence.save(snapshot())
    }

    private func recordFrequent(from item: GroceryItem) {
        let key = item.name.lowercased()
        if let i = frequents.firstIndex(where: { $0.name.lowercased() == key }) {
            frequents[i].useCount += 1
            frequents[i].lastUsedAt = Date()
            frequents[i].category = item.category
            frequents[i].defaultQuantity = item.quantity
        } else {
            frequents.append(
                FrequentItem(
                    name: item.name,
                    category: item.category,
                    defaultQuantity: item.quantity
                )
            )
        }
        if frequents.count > 40 {
            frequents = Array(topFrequents.prefix(30))
        }
    }

    private func pushUndo(_ payload: UndoPayload) {
        undoPayload = payload
    }

    private func haptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
}
