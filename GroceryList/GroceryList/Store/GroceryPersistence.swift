// GroceryPersistence.swift
// Loads AppSnapshot with migration from legacy [GroceryItem] JSON arrays.

import Foundation

enum GroceryPersistence {
    static var fileURL: URL {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return documents.appendingPathComponent("grocery_app.json")
    }

    /// Legacy path from earlier builds.
    static var legacyFileURL: URL {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return documents.appendingPathComponent("grocery_list.json")
    }

    static func load() -> AppSnapshot {
        if let snapshot = decodeSnapshot(at: fileURL) {
            return snapshot
        }
        if let legacyItems = decodeLegacyItems(at: legacyFileURL) {
            let list = ShoppingList(name: "My List", items: legacyItems)
            let migrated = AppSnapshot(
                schemaVersion: AppSnapshot.currentSchema,
                lists: [list],
                activeListId: list.id,
                hasSeenOnboarding: true,
                lastCategory: legacyItems.last?.category ?? .produce,
                frequents: [],
                isTripMode: false,
                sortByAisle: true
            )
            save(migrated)
            return migrated
        }
        return .fresh()
    }

    static func save(_ snapshot: AppSnapshot) {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(snapshot)
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            #if DEBUG
            print("GroceryPersistence.save failed: \(error)")
            #endif
        }
    }

    private static func decodeSnapshot(at url: URL) -> AppSnapshot? {
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(AppSnapshot.self, from: data)
        } catch {
            return nil
        }
    }

    private static func decodeLegacyItems(at url: URL) -> [GroceryItem]? {
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([GroceryItem].self, from: data)
        } catch {
            return nil
        }
    }
}
