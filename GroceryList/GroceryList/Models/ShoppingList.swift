// ShoppingList.swift
// Multiple named lists (Weekly, Costco, Party…) — local only.

import Foundation

struct ShoppingList: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var name: String
    var items: [GroceryItem]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        items: [GroceryItem] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.items = items
        self.createdAt = createdAt
    }

    var outstandingCount: Int { items.filter { !$0.isCompleted }.count }
    var completedCount: Int { items.filter(\.isCompleted).count }
}

struct FrequentItem: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var name: String
    var category: GroceryCategory
    var defaultQuantity: Int
    var useCount: Int
    var lastUsedAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        category: GroceryCategory,
        defaultQuantity: Int = 1,
        useCount: Int = 1,
        lastUsedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.defaultQuantity = max(1, defaultQuantity)
        self.useCount = useCount
        self.lastUsedAt = lastUsedAt
    }
}

/// Saved grocery market pin — local only, drives the in-app MapKit screen.
struct PreferredMarket: Identifiable, Codable, Equatable, Hashable {
    var id: UUID
    var name: String
    var address: String
    var latitude: Double
    var longitude: Double

    init(
        id: UUID = UUID(),
        name: String,
        address: String,
        latitude: Double,
        longitude: Double
    ) {
        self.id = id
        self.name = name
        self.address = address
        self.latitude = latitude
        self.longitude = longitude
    }
}

struct AppSnapshot: Codable, Equatable {
    var schemaVersion: Int
    var lists: [ShoppingList]
    var activeListId: UUID
    var hasSeenOnboarding: Bool
    var lastCategory: GroceryCategory
    var frequents: [FrequentItem]
    var isTripMode: Bool
    /// When true, outstanding items sort by category aisle order, then name.
    var sortByAisle: Bool
    var preferredMarket: PreferredMarket?

    static let currentSchema = 4

    enum CodingKeys: String, CodingKey {
        case schemaVersion, lists, activeListId, hasSeenOnboarding
        case lastCategory, frequents, isTripMode, sortByAisle, preferredMarket
    }

    init(
        schemaVersion: Int,
        lists: [ShoppingList],
        activeListId: UUID,
        hasSeenOnboarding: Bool,
        lastCategory: GroceryCategory,
        frequents: [FrequentItem],
        isTripMode: Bool,
        sortByAisle: Bool = true,
        preferredMarket: PreferredMarket? = nil
    ) {
        self.schemaVersion = schemaVersion
        self.lists = lists
        self.activeListId = activeListId
        self.hasSeenOnboarding = hasSeenOnboarding
        self.lastCategory = lastCategory
        self.frequents = frequents
        self.isTripMode = isTripMode
        self.sortByAisle = sortByAisle
        self.preferredMarket = preferredMarket
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try c.decodeIfPresent(Int.self, forKey: .schemaVersion) ?? 2
        lists = try c.decodeIfPresent([ShoppingList].self, forKey: .lists) ?? []
        activeListId = try c.decodeIfPresent(UUID.self, forKey: .activeListId) ?? UUID()
        hasSeenOnboarding = try c.decodeIfPresent(Bool.self, forKey: .hasSeenOnboarding) ?? false
        lastCategory = try c.decodeIfPresent(GroceryCategory.self, forKey: .lastCategory) ?? .produce
        frequents = try c.decodeIfPresent([FrequentItem].self, forKey: .frequents) ?? []
        isTripMode = try c.decodeIfPresent(Bool.self, forKey: .isTripMode) ?? false
        sortByAisle = try c.decodeIfPresent(Bool.self, forKey: .sortByAisle) ?? true
        preferredMarket = try c.decodeIfPresent(PreferredMarket.self, forKey: .preferredMarket)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(schemaVersion, forKey: .schemaVersion)
        try c.encode(lists, forKey: .lists)
        try c.encode(activeListId, forKey: .activeListId)
        try c.encode(hasSeenOnboarding, forKey: .hasSeenOnboarding)
        try c.encode(lastCategory, forKey: .lastCategory)
        try c.encode(frequents, forKey: .frequents)
        try c.encode(isTripMode, forKey: .isTripMode)
        try c.encode(sortByAisle, forKey: .sortByAisle)
        try c.encodeIfPresent(preferredMarket, forKey: .preferredMarket)
    }

    static func fresh() -> AppSnapshot {
        let list = ShoppingList(name: "My List")
        return AppSnapshot(
            schemaVersion: currentSchema,
            lists: [list],
            activeListId: list.id,
            hasSeenOnboarding: false,
            lastCategory: .produce,
            frequents: [],
            isTripMode: false,
            sortByAisle: true,
            preferredMarket: nil
        )
    }
}
