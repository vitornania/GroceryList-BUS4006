// StoreFloorLayout.swift
// Schematic in-store aisle map — typical supermarket walk order (local, not GPS).

import Foundation
import CoreGraphics

struct StoreAisle: Identifiable, Hashable {
    var id: String
    var title: String
    var subtitle: String
    var categories: [GroceryCategory]
    /// Normalized rect inside the floor plan (0…1).
    var rect: CGRect
    var walkOrder: Int
}

enum StoreFloorLayout {
    /// Top-down store: entrance at bottom, produce wall at top, aisles in the middle.
    static let aisles: [StoreAisle] = [
        StoreAisle(
            id: "produce",
            title: "Produce",
            subtitle: "Front wall",
            categories: [.produce],
            rect: CGRect(x: 0.06, y: 0.06, width: 0.88, height: 0.14),
            walkOrder: 0
        ),
        StoreAisle(
            id: "bakery",
            title: "Bakery",
            subtitle: "Left corner",
            categories: [.bakery],
            rect: CGRect(x: 0.06, y: 0.24, width: 0.28, height: 0.16),
            walkOrder: 1
        ),
        StoreAisle(
            id: "meat",
            title: "Meat & Fish",
            subtitle: "Back left",
            categories: [.meatAndFish],
            rect: CGRect(x: 0.06, y: 0.44, width: 0.28, height: 0.18),
            walkOrder: 2
        ),
        StoreAisle(
            id: "pantry",
            title: "Pantry",
            subtitle: "Aisle 3–4",
            categories: [.pantry],
            rect: CGRect(x: 0.38, y: 0.24, width: 0.28, height: 0.18),
            walkOrder: 3
        ),
        StoreAisle(
            id: "beverages",
            title: "Beverages",
            subtitle: "Aisle 5",
            categories: [.beverages],
            rect: CGRect(x: 0.70, y: 0.24, width: 0.24, height: 0.18),
            walkOrder: 4
        ),
        StoreAisle(
            id: "frozen",
            title: "Frozen",
            subtitle: "Aisle 6",
            categories: [.frozen],
            rect: CGRect(x: 0.38, y: 0.46, width: 0.28, height: 0.16),
            walkOrder: 5
        ),
        StoreAisle(
            id: "household",
            title: "Household",
            subtitle: "Aisle 7",
            categories: [.household, .other],
            rect: CGRect(x: 0.70, y: 0.46, width: 0.24, height: 0.16),
            walkOrder: 6
        ),
        StoreAisle(
            id: "dairy",
            title: "Dairy",
            subtitle: "Cold wall",
            categories: [.dairy],
            rect: CGRect(x: 0.06, y: 0.68, width: 0.88, height: 0.14),
            walkOrder: 7
        )
    ]

    static let entranceLabel = "Entrance / checkout"
    static let entranceRect = CGRect(x: 0.30, y: 0.86, width: 0.40, height: 0.08)

    static func aisle(for category: GroceryCategory) -> StoreAisle {
        aisles.first(where: { $0.categories.contains(category) }) ?? aisles.last!
    }

    static func suggestedPath(for items: [GroceryItem]) -> [StoreAisle] {
        let outstanding = items.filter { !$0.isCompleted }
        let needed = Set(outstanding.map { aisle(for: $0.category).id })
        return aisles
            .filter { needed.contains($0.id) }
            .sorted { $0.walkOrder < $1.walkOrder }
    }
}
