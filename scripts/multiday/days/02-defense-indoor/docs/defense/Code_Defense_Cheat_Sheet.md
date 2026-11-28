# Code Defense Cheat Sheet

Keep answers short. Point at files when asked.

## Team slices (fill names)

| # | Owner | Owns |
|---|-------|------|
| 1 | | Models + persistence (`GroceryItem`, `ShoppingList`, `GroceryPersistence`) |
| 2 | | Store API (`GroceryStore` CRUD, undo, trip, recipes) |
| 3 | | Main UI (`ContentView`, rows, Add/Edit) |
| 4 | | Stretch UX (trip, onboarding, share, search) |
| 5 | | Indoor map + docs / recordings index |

## AI accept / modify / reject (memorize)

| Decision | Example |
|----------|---------|
| **Rejected** | SwiftData / Firebase / CloudKit — proposal is local JSON only |
| **Modified** | Taste/Motion/21st ideas → SwiftUI springs + `rotation3DEffect`, not React |
| **Accepted** | JSON Documents persistence; undo toast; indoor pathfinding map |

## Likely professor questions

**Why JSON instead of Core Data?**  
Offline class scope, easy to inspect, matches proposal, simpler to defend.

**What does `id: UUID` buy you?**  
Stable edit/delete/toggle even when two items share a name.

**How does persistence survive relaunch?**  
`GroceryPersistence` encodes `AppSnapshot` to Documents/`grocery_app.json` after mutations.

**Is the indoor map “real Google Maps Indoor”?**  
No. It’s a schematic corridor graph + blue route (no venue tiles / beacons). We document that limit; outdoor MapKit is separate for driving directions.

**Show me an AI rejection.**  
Prompt Log #01 — rejected cloud stacks; kept JSON.

**Where is multi-list stored?**  
`AppSnapshot.lists` + `activeListId` in the same JSON file (schema v4).

## 60-second demo order

1. Add item → complete → undo delete  
2. Open **Indoor map** → Start → check Avocados  
3. Trip mode → exit  
4. Open Prompt Log → point at Rejected SwiftData line  

## Don’t say

- “AI wrote the whole app.”  
- “It’s connected to Google Indoor.”  
- “We used Firebase.”  
