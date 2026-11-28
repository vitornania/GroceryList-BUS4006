# Code Defense Cheat Sheet (5–10 min each)

Everyone should understand the whole app; emphasize your owned slice.

## Shared answers

| Question | Short answer |
|----------|--------------|
| What does `id` store? | A `UUID` so edit/delete/toggle hit the correct item even if names duplicate. |
| Why an observable store? | One source of truth; SwiftUI views refresh when `items` change; mutations call `persist()`. |
| What happens on Save? | Trim name → validate non-empty → `addItem` or `updateItem` → JSON save → dismiss sheet. |
| How is completion identified? | Find item by `id`, toggle `isCompleted`, animate list regroup. |
| How is data saved? | `JSONEncoder` writes `[GroceryItem]` to Documents/`grocery_list.json` atomically. |
| On launch / no file? | `GroceryPersistence.load()` returns `[]` — empty state, no crash. |
| Why enum for category? | Prevents inconsistent free-text categories. |
| What did AI generate? | See Prompt Log — models/forms/persistence drafts. |
| What did humans change? | Enum category, reject SwiftData/Firebase, taste→SwiftUI theme, a11y, confirms. |
| Rejected AI idea? | SwiftData / Core Data / Firebase — proposal is local JSON only (Prompt #01). |

## Suggested ownership (brief §18)

| Person | Own & explain |
|--------|----------------|
| 1 | Architecture, `GroceryItem`, `GroceryCategory`, Xcode setup |
| 2 | `ContentView` list, sections, completion, outstanding count |
| 3 | `AddEditItemView`, validation, swipe edit/delete |
| 4 | `GroceryStore`, `GroceryPersistence`, load/save edge cases |
| 5 | Empty state, `AppTheme`, docs, testing checklist, recordings index |

## Demo script (30 seconds)

Empty → Add bananas Produce → Add milk Dairy qty 2 → Complete bananas → Clear Completed → Kill app → Relaunch → milk still there.
