// GroceryStore.swift
// Observable store owning the grocery array. AI-assisted structure;
// human kept mutations + auto-save simple (no Combine pipelines).

import Foundation
import Observation
import SwiftUI

@Observable
final class GroceryStore {
    private(set) var items: [GroceryItem] = []

    var outstandingCount: Int {
        items.filter { !$0.isCompleted }.count
    }

    var hasCompletedItems: Bool {
        items.contains { $0.isCompleted }
    }

    var isEmpty: Bool {
        items.isEmpty
    }

    /// Active (incomplete) items grouped by category, categories ordered as enum.
    var activeSections: [(category: GroceryCategory, items: [GroceryItem])] {
        let active = items.filter { !$0.isCompleted }
        return GroceryCategory.allCases.compactMap { category in
            let grouped = active.filter { $0.category == category }
            guard !grouped.isEmpty else { return nil }
            return (category, grouped)
        }
    }

    var completedItems: [GroceryItem] {
        items.filter(\.isCompleted)
    }

    init(loadFromDisk: Bool = true) {
        if loadFromDisk {
            items = GroceryPersistence.load()
        }
    }

    func addItem(name: String, category: GroceryCategory, quantity: Int) {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let item = GroceryItem(name: trimmed, category: category, quantity: quantity)
        withAnimation(AppTheme.listSpring) {
            items.append(item)
        }
        persist()
    }

    func updateItem(_ item: GroceryItem) {
        guard let index = items.firstIndex(where: { $0.id == item.id }) else { return }
        var updated = item
        updated.name = item.name.trimmingCharacters(in: .whitespacesAndNewlines)
        updated.quantity = max(1, item.quantity)
        guard !updated.name.isEmpty else { return }
        withAnimation(AppTheme.listSpring) {
            items[index] = updated
        }
        persist()
    }

    func deleteItem(id: UUID) {
        withAnimation(AppTheme.listSpring) {
            items.removeAll { $0.id == id }
        }
        persist()
    }

    func toggleCompletion(id: UUID) {
        guard let index = items.firstIndex(where: { $0.id == id }) else { return }
        withAnimation(AppTheme.listSpring) {
            items[index].isCompleted.toggle()
        }
        persist()
    }

    func clearCompleted() {
        withAnimation(AppTheme.listSpring) {
            items.removeAll { $0.isCompleted }
        }
        persist()
    }

    func clearAll() {
        withAnimation(AppTheme.listSpring) {
            items.removeAll()
        }
        persist()
    }

    private func persist() {
        GroceryPersistence.save(items)
    }
}
