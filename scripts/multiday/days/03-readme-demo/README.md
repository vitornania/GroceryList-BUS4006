# GroceryList

BUS 4006 Mobile Development — SwiftUI grocery list with local JSON persistence and documented AI-assisted development (+7% evidence package).

**Repository:** https://github.com/vitornania/GroceryList-BUS4006

## Team

Fabio Byate · Vitor Nania · Igor Alves · Saad Almorad · Noah Alfieri

## Open in Xcode

```text
GroceryList/GroceryList.xcodeproj
```

Requires full **Xcode 16+** (not only Command Line Tools). See [docs/04_How_To.md](docs/04_How_To.md).

## Feature matrix

| Feature | Status |
|---------|--------|
| Add / edit / delete / complete | ✅ |
| Category sections + aisle sort | ✅ |
| Local JSON persistence (`AppSnapshot` v4) | ✅ |
| Search, share, undo, haptics | ✅ |
| Favorites + frequent quick-add | ✅ |
| Multi-list | ✅ |
| Trip mode + celebration | ✅ |
| Recipes → ingredients | ✅ |
| Barcode suggest (offline catalog + camera) | ✅ |
| Outdoor market directions (MapKit) | ✅ |
| **Indoor Google-Maps-style store nav** | ✅ |
| CloudKit / accounts | ❌ rejected (proposal) |

## What’s included

| Area | Path |
|------|------|
| App source | `GroceryList/GroceryList/` |
| Architecture & wireframes | `docs/01_Architecture_and_Spec.md`, `docs/wireframes/` |
| Design system | `docs/DESIGN.md` |
| AI Prompt Log / Journal | `docs/02_AI_Prompt_Log.md`, `docs/03_AI_Development_Journal.md` |
| Multi-day commit plan | `docs/07_MultiDay_Commit_Plan.md` |
| Demo script | `docs/DEMO_SCRIPT.md` |
| Defense prep | `docs/defense/` |

## Design links

- Wireframes: https://www.figma.com/design/PJpE0sdPBTJu6hEsfj3p0r  
- User flow: https://www.figma.com/board/SCMvefkxwp0IDjQ3pkZk8f  

## Stack

SwiftUI · `@Observable` store · JSON in Documents · iOS 17+ · No cloud / no login

## Multi-day commits

Daily auto-commits: `./scripts/multiday/run-day.sh` (see plan doc). Still record real AI videos yourself.
