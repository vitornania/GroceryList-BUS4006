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

    /// SF Symbol for section headers / pickers (taste: icons over emoji).
    var symbolName: String {
        switch self {
        case .produce: return "leaf.fill"
        case .dairy: return "cup.and.saucer.fill"
        case .meatAndFish: return "fish.fill"
        case .bakery: return "birthday.cake.fill"
        case .frozen: return "snowflake"
        case .pantry: return "cabinet.fill"
        case .beverages: return "wineglass.fill"
        case .household: return "house.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }
}
