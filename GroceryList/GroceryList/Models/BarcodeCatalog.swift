// BarcodeCatalog.swift
// Offline barcode → product name suggestions for demos / known UPCs.

import Foundation

enum BarcodeCatalog {
    /// Common demo UPCs / EAN-ish codes → grocery suggestions.
    static let known: [String: (name: String, category: GroceryCategory)] = [
        "0049000006146": ("Coca-Cola 12-pack", .beverages),
        "0012000001086": ("Tropicana Orange Juice", .beverages),
        "0028400012345": ("Lay's Classic Chips", .pantry),
        "0038000123456": ("Cheerios", .pantry),
        "0011111084600": ("Horizon Organic Milk", .dairy),
        "0020700123456": ("Organic Bananas", .produce),
        "0072250023456": ("Dave's Killer Bread", .bakery),
        "0021111098765": ("Atlantic Salmon", .meatAndFish),
        "0036800123456": ("Oatly Oat Milk", .dairy),
        "0041812000000": ("Chobani Greek Yogurt", .dairy)
    ]

    static func suggestion(for code: String) -> (name: String, category: GroceryCategory)? {
        let trimmed = code.trimmingCharacters(in: .whitespacesAndNewlines)
        if let hit = known[trimmed] { return hit }
        // Soft match: ignore leading zeros differences
        let stripped = String(trimmed.drop(while: { $0 == "0" }))
        for (key, value) in known {
            if String(key.drop(while: { $0 == "0" })) == stripped { return value }
        }
        return nil
    }
}
