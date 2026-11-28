// GroceryItem.swift
// AI-assisted Codable + Identifiable model; category kept as GroceryCategory enum
// (not String) to prevent inconsistent values — human modification after AI draft.

import Foundation

struct GroceryItem: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var name: String
    var category: GroceryCategory
    var quantity: Int
    var isCompleted: Bool

    init(
        id: UUID = UUID(),
        name: String,
        category: GroceryCategory,
        quantity: Int = 1,
        isCompleted: Bool = false
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.quantity = max(1, quantity)
        self.isCompleted = isCompleted
    }
}
