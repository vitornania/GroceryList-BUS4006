// GroceryPersistence.swift
// AI-assisted JSON encode/decode to Documents directory.
// Human change: empty first-launch returns [] instead of throwing (Prompt # reject path for Core Data also applies here).

import Foundation

enum GroceryPersistence {
    static var fileURL: URL {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return documents.appendingPathComponent("grocery_list.json")
    }

    static func load() -> [GroceryItem] {
        let url = fileURL
        guard FileManager.default.fileExists(atPath: url.path) else {
            return []
        }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            return try decoder.decode([GroceryItem].self, from: data)
        } catch {
            // Corrupt or unreadable file: start empty rather than crash.
            return []
        }
    }

    static func save(_ items: [GroceryItem]) {
        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(items)
            try data.write(to: fileURL, options: [.atomic])
        } catch {
            // Persistence failures are logged for debugging; UI keeps in-memory state.
            #if DEBUG
            print("GroceryPersistence.save failed: \(error)")
            #endif
        }
    }
}
