# GroceryList — Architecture & Specification

**Course:** BUS 4006 Mobile Development  
**Team:** Fabio Byate, Vitor Nania, Igor Alves, Saad Almorad, Noah Alfieri  
**Stack:** macOS · Xcode · Swift · SwiftUI · iOS  
**Created:** before / at start of major code generation (planning artifacts first)

---

## A. App Purpose

GroceryList gives shoppers one simple place to create, organize, and manage a grocery list before and during a trip. Items are grouped by category, can be marked complete while shopping, and are saved locally so the list survives app relaunches — no account or internet required.

## B. Core Requirements

- Add item (name, category, quantity)
- Edit / delete item
- Mark complete / uncomplete; Completed section
- Outstanding item count
- Clear Completed / Clear All with confirmation
- Local JSON persistence + empty first launch
- Empty state; light/dark appearance
- Optional: simple list animations (implemented)

Stretch (shipped, still local-only): search, share text, frequents/favorites, multi-list, trip mode, onboarding, notes, aisle sort, recipes → items, barcode suggest. Out of scope: CloudKit / accounts.

## C. Wireframes

Figma: https://www.figma.com/design/PJpE0sdPBTJu6hEsfj3p0r  

Also see text backups in [`docs/wireframes/`](wireframes/).

1. **Main List** — title, Add, menu, outstanding counter, category sections, completed section  
2. **Add/Edit Item** — Form sheet: name, category picker, quantity stepper, Cancel/Save  
3. **Empty State** — cart symbol + guidance to add first item  

## D. User Flow

FigJam: https://www.figma.com/board/SCMvefkxwp0IDjQ3pkZk8f  

```
Launch → Load JSON → Main List
  ├─ (empty) Empty State → Add → Save → List
  ├─ Add / Edit → Save → List (+ persist)
  ├─ Delete → List
  ├─ Toggle Complete → List (Completed section)
  ├─ Clear Completed → Confirm → List
  └─ Clear All → Confirm → Empty
```

## E. Data Schema

### GroceryItem

| Field | Type | Notes |
|-------|------|-------|
| id | UUID | Stable identity for edit/delete/toggle |
| name | String | Trimmed; blank not allowed on save |
| category | GroceryCategory | Enum, not free-text |
| quantity | Int | ≥ 1 |
| isCompleted | Bool | Drives Completed section |

### GroceryCategory (fixed)

Produce, Dairy, Meat and Fish, Bakery, Frozen, Pantry, Beverages, Household, Other

## F. High-Level Architecture

```
SwiftUI Views
    ↓ observes
GroceryStore (@Observable)
    ↓ owns
[GroceryItem]
    ↓ encode/decode
GroceryPersistence (JSON)
    ↓
Documents/grocery_list.json
```

No Core Data, SwiftData, Firebase, or CloudKit — local JSON only (aligned with proposal; see Prompt Log rejection).

## G. Design System

See [`DESIGN.md`](DESIGN.md) — taste-skill rules adapted for SwiftUI utility UI (variance 3, motion 4, density 5, emerald accent).

## H. Project Structure

```
GroceryList/
  GroceryList.xcodeproj
  GroceryList/
    GroceryListApp.swift
    Models/
    Store/
    Views/
    Theme/
    Assets.xcassets
docs/
```
