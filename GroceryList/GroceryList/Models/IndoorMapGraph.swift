// IndoorMapGraph.swift
// Corridor graph for in-store navigation (schematic Google-Maps-style pathfinding).

import CoreGraphics
import Foundation

struct IndoorNode: Identifiable, Hashable {
    var id: String
    var point: CGPoint
    var label: String?
    var category: GroceryCategory?
    var isEntrance: Bool = false
}

struct IndoorEdge: Hashable {
    var a: String
    var b: String
}

struct IndoorStep: Identifiable, Hashable {
    var id: String { "\(index)-\(instruction)" }
    var index: Int
    var instruction: String
    var distanceMeters: Int
    var nodeId: String
}

enum IndoorMapGraph {
    /// Coordinate space 0…1000 × 0…1400 (smaller Y = back of store).
    static let mapSize = CGSize(width: 1000, height: 1400)

    static let layoutNodes: [IndoorNode] = [
        .init(id: "entrance", point: CGPoint(x: 500, y: 1320), label: "Entrance", isEntrance: true),
        .init(id: "front_hub", point: CGPoint(x: 500, y: 1120), label: "Front"),
        .init(id: "dairy", point: CGPoint(x: 180, y: 1120), label: "Dairy", category: .dairy),
        .init(id: "center_hub", point: CGPoint(x: 500, y: 760)),
        .init(id: "pantry", point: CGPoint(x: 300, y: 760), label: "Pantry", category: .pantry),
        .init(id: "beverages", point: CGPoint(x: 700, y: 760), label: "Beverages", category: .beverages),
        .init(id: "frozen", point: CGPoint(x: 300, y: 560), label: "Frozen", category: .frozen),
        .init(id: "household", point: CGPoint(x: 700, y: 560), label: "Household", category: .household),
        .init(id: "other", point: CGPoint(x: 860, y: 560), label: "Other", category: .other),
        .init(id: "back_hub", point: CGPoint(x: 500, y: 360)),
        .init(id: "bakery", point: CGPoint(x: 180, y: 360), label: "Bakery", category: .bakery),
        .init(id: "meat", point: CGPoint(x: 820, y: 360), label: "Meat & Fish", category: .meatAndFish),
        .init(id: "produce", point: CGPoint(x: 500, y: 160), label: "Produce", category: .produce)
    ]

    static let edges: [IndoorEdge] = [
        .init(a: "entrance", b: "front_hub"),
        .init(a: "front_hub", b: "dairy"),
        .init(a: "front_hub", b: "center_hub"),
        .init(a: "center_hub", b: "pantry"),
        .init(a: "center_hub", b: "beverages"),
        .init(a: "pantry", b: "frozen"),
        .init(a: "beverages", b: "household"),
        .init(a: "household", b: "other"),
        .init(a: "frozen", b: "back_hub"),
        .init(a: "household", b: "back_hub"),
        .init(a: "center_hub", b: "back_hub"),
        .init(a: "back_hub", b: "bakery"),
        .init(a: "back_hub", b: "meat"),
        .init(a: "back_hub", b: "produce")
    ]

    /// Shelf blocks drawn as “buildings” beside corridors.
    static let shelves: [CGRect] = [
        CGRect(x: 60, y: 80, width: 880, height: 90),      // produce wall
        CGRect(x: 60, y: 280, width: 90, height: 160),     // bakery wall
        CGRect(x: 850, y: 280, width: 90, height: 160),    // meat wall
        CGRect(x: 210, y: 480, width: 70, height: 360),    // left aisle shelves
        CGRect(x: 390, y: 480, width: 70, height: 360),
        CGRect(x: 540, y: 480, width: 70, height: 360),
        CGRect(x: 720, y: 480, width: 70, height: 360),
        CGRect(x: 60, y: 1040, width: 880, height: 90)     // dairy / front wall
    ]

    static var nodeById: [String: IndoorNode] {
        Dictionary(uniqueKeysWithValues: layoutNodes.map { ($0.id, $0) })
    }

    static func node(for category: GroceryCategory) -> IndoorNode {
        layoutNodes.first(where: { $0.category == category })
            ?? layoutNodes.first(where: { $0.id == "other" })!
    }

    static func shortestPath(from startId: String, to endId: String) -> [IndoorNode] {
        guard startId != endId else {
            return nodeById[startId].map { [$0] } ?? []
        }
        var adjacency: [String: [String]] = [:]
        for edge in edges {
            adjacency[edge.a, default: []].append(edge.b)
            adjacency[edge.b, default: []].append(edge.a)
        }

        var queue = [startId]
        var cameFrom: [String: String] = [:]
        var visited: Set<String> = [startId]
        var head = 0
        while head < queue.count {
            let current = queue[head]; head += 1
            if current == endId { break }
            for next in adjacency[current, default: []] where !visited.contains(next) {
                visited.insert(next)
                cameFrom[next] = current
                queue.append(next)
            }
        }

        guard visited.contains(endId) else { return [] }
        var pathIds = [endId]
        var cursor = endId
        while cursor != startId, let prev = cameFrom[cursor] {
            pathIds.append(prev)
            cursor = prev
        }
        pathIds.reverse()
        return pathIds.compactMap { nodeById[$0] }
    }

    static func route(for items: [GroceryItem], startingAt startId: String = "entrance") -> [IndoorNode] {
        let outstanding = items.filter { !$0.isCompleted }
        guard !outstanding.isEmpty else {
            return [nodeById[startId]].compactMap { $0 }
        }

        let remainingCategories = Array(Set(outstanding.map(\.category)))
            .sorted { StoreFloorLayout.aisle(for: $0).walkOrder < StoreFloorLayout.aisle(for: $1).walkOrder }

        var full: [IndoorNode] = []
        var current = startId
        for category in remainingCategories {
            let target = node(for: category).id
            let segment = shortestPath(from: current, to: target)
            if full.isEmpty {
                full = segment
            } else if segment.count > 1 {
                full.append(contentsOf: segment.dropFirst())
            }
            current = target
        }
        return full
    }

    static func steps(along path: [IndoorNode]) -> [IndoorStep] {
        guard path.count >= 2 else { return [] }
        var result: [IndoorStep] = []
        for i in 0..<(path.count - 1) {
            let a = path[i]
            let b = path[i + 1]
            let dx = b.point.x - a.point.x
            let dy = b.point.y - a.point.y
            let meters = max(5, Int(hypot(dx, dy) / 10))
            let instruction: String
            if let label = b.label, b.category != nil {
                instruction = "Continue to \(label)"
            } else if b.isEntrance {
                instruction = "Head to Entrance / Checkout"
            } else if abs(dx) > abs(dy) {
                instruction = dx > 0 ? "Turn right" : "Turn left"
            } else {
                instruction = dy < 0 ? "Go straight (toward back)" : "Go straight (toward front)"
            }
            result.append(
                IndoorStep(index: i + 1, instruction: instruction, distanceMeters: meters, nodeId: b.id)
            )
        }
        return result
    }
}
