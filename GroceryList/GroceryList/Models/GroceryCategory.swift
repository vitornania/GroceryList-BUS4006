// GroceryCategory.swift
// AI-assisted enum; human refined display labels to match Architecture & Spec.

import Foundation

enum GroceryCategory: String, CaseIterable, Codable, Identifiable, Hashable {
    case produce = "Produce"
    case dairy = "Dairy"
    case meatAndFish = "Meat and Fish"
    case bakery = "Bakery"
    case frozen = "Frozen"
    case pantry = "Pantry"
    case beverages = "Beverages"
    case household = "Household"
    case other = "Other"

    var id: String { rawValue }

    var sortOrder: Int {
        Self.allCases.firstIndex(of: self) ?? 0
    }
}
