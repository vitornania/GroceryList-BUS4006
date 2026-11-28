// Recipe.swift
// Local recipe templates expand into grocery items — offline stretch feature.

import Foundation

struct RecipeIngredient: Identifiable, Hashable {
    var id: String { "\(name)-\(category.rawValue)" }
    var name: String
    var category: GroceryCategory
    var quantity: Int
    var notes: String

    init(name: String, category: GroceryCategory, quantity: Int = 1, notes: String = "") {
        self.name = name
        self.category = category
        self.quantity = max(1, quantity)
        self.notes = notes
    }
}

struct Recipe: Identifiable, Hashable {
    var id: String
    var title: String
    var symbolName: String
    var blurb: String
    var ingredients: [RecipeIngredient]
}

enum RecipeCatalog {
    static let all: [Recipe] = [
        Recipe(
            id: "avocado-toast",
            title: "Avocado Toast",
            symbolName: "fork.knife",
            blurb: "Quick breakfast for two",
            ingredients: [
                .init(name: "Avocados", category: .produce, quantity: 2, notes: "Ripe"),
                .init(name: "Sourdough", category: .bakery, quantity: 1),
                .init(name: "Eggs", category: .dairy, quantity: 4),
                .init(name: "Lemon", category: .produce, quantity: 1),
                .init(name: "Chili flakes", category: .pantry)
            ]
        ),
        Recipe(
            id: "salmon-dinner",
            title: "Salmon Dinner",
            symbolName: "fish.fill",
            blurb: "Sheet-pan weeknight meal",
            ingredients: [
                .init(name: "Salmon fillets", category: .meatAndFish, quantity: 2, notes: "Skin on"),
                .init(name: "Asparagus", category: .produce, quantity: 1),
                .init(name: "Baby potatoes", category: .produce, quantity: 1),
                .init(name: "Olive oil", category: .pantry),
                .init(name: "Garlic", category: .produce, quantity: 1, notes: "1 head"),
                .init(name: "Lemon", category: .produce, quantity: 1)
            ]
        ),
        Recipe(
            id: "taco-night",
            title: "Taco Night",
            symbolName: "flame.fill",
            blurb: "Feeds about four",
            ingredients: [
                .init(name: "Ground beef", category: .meatAndFish, quantity: 1, notes: "1 lb"),
                .init(name: "Tortillas", category: .bakery, quantity: 1, notes: "Pack of 10"),
                .init(name: "Cheddar", category: .dairy, quantity: 1),
                .init(name: "Romaine", category: .produce, quantity: 1),
                .init(name: "Tomatoes", category: .produce, quantity: 3),
                .init(name: "Salsa", category: .pantry),
                .init(name: "Limes", category: .produce, quantity: 2)
            ]
        ),
        Recipe(
            id: "smoothie",
            title: "Green Smoothie",
            symbolName: "leaf.fill",
            blurb: "Blender breakfast",
            ingredients: [
                .init(name: "Spinach", category: .produce, quantity: 1),
                .init(name: "Bananas", category: .produce, quantity: 2),
                .init(name: "Frozen mango", category: .frozen, quantity: 1),
                .init(name: "Oat milk", category: .dairy, quantity: 1, notes: "Barista"),
                .init(name: "Greek yogurt", category: .dairy, quantity: 1)
            ]
        ),
        Recipe(
            id: "pasta-night",
            title: "Pasta Night",
            symbolName: "circle.grid.cross.fill",
            blurb: "Pantry-friendly dinner",
            ingredients: [
                .init(name: "Spaghetti", category: .pantry, quantity: 1),
                .init(name: "Marinara", category: .pantry, quantity: 1),
                .init(name: "Parmesan", category: .dairy, quantity: 1),
                .init(name: "Basil", category: .produce, quantity: 1),
                .init(name: "Garlic", category: .produce, quantity: 1)
            ]
        )
    ]
}
