# Code Defense Cheat Sheet

Everyone should understand the whole app; emphasize your owned slice. Fill names before class.

## Team slices

| Owner | Owns & can explain |
|-------|--------------------|
| Fabio Byate | |
| Vitor Nania | |
| Igor Alves | |
| Saad Almorad | |
| Noah Alfieri | |

Suggested coverage (assign one each):

1. Models + persistence — `GroceryItem`, `ShoppingList` / `AppSnapshot`, `GroceryPersistence`
2. Store API — `GroceryStore` CRUD, undo, trip, recipes, aisle sort
3. Main UI — `ContentView`, `GroceryItemRow`, `AddEditItemView`
4. Stretch UX — onboarding, search/share/favorites, trip mode, barcode
5. Indoor map + docs — `IndoorMapGraph`, `IndoorNavMapView`, Prompt Log / recordings

## Shared answers

| Question | Short answer |
|----------|--------------|
| What does `id` store? | A `UUID` so edit/delete/toggle hit the correct item even if names duplicate. |
| Why `@Observable` store? | One source of truth; views refresh on mutation; mutations call `persist()`. |
| How is data saved? | `GroceryPersistence` encodes `AppSnapshot` (schema v4) to Documents/`grocery_app.json`. |
| On launch / corrupt file? | Decode fails → safe empty snapshot / lists — no crash. |
| Why JSON not Core Data / Firebase? | Proposal is offline local only; Prompt Log #01 **rejected** cloud stacks. |
| Multi-list where? | `AppSnapshot.lists` + `activeListId`; each list owns its items. |
| Indoor map “real Google Indoor”? | **No.** Schematic corridor graph + blue route. Outdoor MapKit is separate for driving directions. |
| What did AI generate vs humans? | AI: drafts for models/UI/map. Humans: keep offline, reject CloudKit, fix seeds, honesty limits, taste→SwiftUI. |

## AI accept / modify / reject (memorize)

| Decision | Example |
|----------|---------|
| **Rejected** | SwiftData / Firebase / CloudKit |
| **Modified** | Taste / Motion / 21st patterns → SwiftUI springs, not React |
| **Accepted** | Local JSON persistence; undo toast; indoor pathfinding map |

## Demo (60s)

Onboarding skip → add item → swipe complete → **Indoor map** → Start (blue route) → check item → Trip mode → mention Prompt Log rejection.

## Before class

- [ ] Every name assigned above
- [ ] Each person walked their files once in Xcode
- [ ] One group dry-run of the demo
- [ ] Indoor honesty line rehearsed
