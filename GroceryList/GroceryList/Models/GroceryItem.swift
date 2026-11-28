// GroceryItem.swift
// Expanded model — notes, favorites, sort order. AI-assisted Codable; human added fields.

import Foundation

struct GroceryItem: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var name: String
    var category: GroceryCategory
    var quantity: Int
    var isCompleted: Bool
    var notes: String
    var isFavorite: Bool
    var sortOrder: Int
    var lastUsedAt: Date?

    init(
        id: UUID = UUID(),
        name: String,
        category: GroceryCategory,
        quantity: Int = 1,
        isCompleted: Bool = false,
        notes: String = "",
        isFavorite: Bool = false,
        sortOrder: Int = 0,
        lastUsedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.quantity = max(1, quantity)
        self.isCompleted = isCompleted
        self.notes = notes
        self.isFavorite = isFavorite
        self.sortOrder = sortOrder
        self.lastUsedAt = lastUsedAt
    }

    /// Backward-compatible decode when older JSON omits new keys.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        name = try c.decode(String.self, forKey: .name)
        category = try c.decode(GroceryCategory.self, forKey: .category)
        quantity = max(1, try c.decodeIfPresent(Int.self, forKey: .quantity) ?? 1)
        isCompleted = try c.decodeIfPresent(Bool.self, forKey: .isCompleted) ?? false
        notes = try c.decodeIfPresent(String.self, forKey: .notes) ?? ""
        isFavorite = try c.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
        sortOrder = try c.decodeIfPresent(Int.self, forKey: .sortOrder) ?? 0
        lastUsedAt = try c.decodeIfPresent(Date.self, forKey: .lastUsedAt)
    }
}
