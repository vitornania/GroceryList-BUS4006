# AI Development Journal — Prompt-to-Code Attribution

Chronological map of major modules → AI assistance → human changes.

| Date | Feature / module | Goal | AI tool | Core prompt | AI output summary | Files affected | Manual changes | Debugging | Outcome |
|------|------------------|------|---------|-------------|-------------------|----------------|----------------|-----------|---------|
| 2026-11-28 | Architecture + design | Lock schema, flow, wireframes before code | Cursor, Figma MCP, taste skills | Design system + wireframes + flow | DESIGN.md, Figma frames, FigJam flow | `docs/*`, Figma links | Chose variance/motion dials for utility app | — | Spec frozen |
| 2026-11-28 | Persistence choice | Pick storage | Cursor | Compare Core Data / SwiftData / Firebase / JSON | Suggested heavier stacks | Prompt Log #01 | **Rejected** cloud/SwiftData | — | JSON only |
| 2026-11-28 | Xcode scaffold | App shell | Cursor | Create SwiftUI project structure | App entry + pbxproj | `GroceryListApp.swift`, `.xcodeproj` | Hand-built pbxproj (Xcode CLI unavailable on machine) | Need full Xcode to Simulator-verify | Project opens when Xcode installed |
| 2026-11-28 | GroceryCategory | Fixed categories | Cursor | Enum with display labels | CaseIterable enum | `Models/GroceryCategory.swift` | Labels match proposal exactly | — | Done |
| 2026-11-28 | GroceryItem | Codable model | Cursor | Identifiable + Codable model | Struct draft with String category | `Models/GroceryItem.swift` | Enum category; quantity clamp | — | Done |
| 2026-11-28 | GroceryStore | State management | Cursor | Observable store API | CRUD + grouping | `Store/GroceryStore.swift` | Spring animations; auto-save hooks | — | Done |
| 2026-11-28 | Main list | Category sections | Cursor | NavigationStack List | ContentView sections | `Views/ContentView.swift`, `GroceryItemRow.swift` | Outstanding badge; a11y | — | Done |
| 2026-11-28 | Add/Edit form | Shared sheet | Cursor | Form sheet only | AddEditItemView Mode | `Views/AddEditItemView.swift` | Save disabled when blank | — | Done |
| 2026-11-28 | Edit / delete | Swipe actions | Cursor | Edit + swipe delete | SwipeActions | ContentView | Edit opens same sheet | — | Done |
| 2026-11-28 | Completion | Toggle + Completed | Cursor | Tap complete behavior | Toggle + section | Store + views | Strikethrough styling | — | Done |
| 2026-11-28 | Clear actions | Destructive confirms | Cursor | Clear Completed / All | confirmationDialog | ContentView | Disabled when N/A | — | Done |
| 2026-11-28 | Persistence | JSON load/save | Cursor | Documents JSON | GroceryPersistence | `Store/GroceryPersistence.swift` | Empty/corrupt → `[]` | — | Done |
| 2026-11-28 | Empty + polish | Taste polish | Cursor, 21st.dev | Empty state + theme | EmptyStateView, AppTheme | Theme + EmptyStateView | SF Symbol not emoji; reduceMotion | — | Done |
| 2026-11-28 | Docs package | +7% evidence | Cursor | How-To, defense, checklist | docs set | `docs/*` | Team fill recordings later | — | Docs ready |
| 2026-11-28 | Waves A–C + premium UI | Search, share, undo, favorites, notes, multi-list, trip, onboarding, prettier chrome | Cursor Agent | "add everything at once… prettier" | Full feature set + glass/emerald redesign | Models, Store, Theme, Views/*, pbxproj | Human: keep offline; fix category seed "Meat and Fish"; shared scheme | Simulator destination iPhone 18 Pro (not 16) | Build succeeded; screenshots in docs/screenshots |
| 2026-11-28 | Wave C leftovers + Wave D | Icon, aisle sort, swipe-complete, recipes, barcode | Cursor Agent | "do the next ones" | Icon asset, RecipeCatalog, BarcodeScanner, row swipe-right, quantity chips | Models/Recipe, Barcode*, Views/*, AppIcon, store sortByAisle | Rejected CloudKit; camera privacy string; demo UPCs for Simulator | Build ok on iPhone 18 Pro | Stretch shipped offline-only |
| 2026-11-28 | Market map | In-app MapKit for grocery markets + preferred pin | Cursor Agent | "map for whatever grocery market… inside grocery" | MarketMapView, location manager, PreferredMarket on snapshot v4 | Store/*, Views/MarketMapView, ContentView chip, TripMode directions | Location usage string; Simulator fallback near Humber | Build succeeded | Map usable without accounts |
| 2026-11-28 | In-store floor map | Aisle schematic driven by list categories | Cursor Agent | "inside the store map" | StoreFloorLayout + StoreFloorMapView; chip + trip entry | Models/StoreFloorLayout, Views/StoreFloorMapView, ContentView | Outdoor MapKit demoted to secondary directions | Build + screenshot | Primary map is now floor plan |
| 2026-11-28 | Indoor Google-Maps-style nav | Zoomable in-store map with blue route + turn-by-turn | Cursor Agent | "actual map inside the store… google maps but inside" | IndoorMapGraph pathfinding + IndoorNavMapView | Models/IndoorMapGraph, Views/IndoorNavMapView, RootView cover | Honest schematic corridors (no Google Indoor tiles); Start animates blue puck | Build + screenshot | Feels like Maps indoors |
| 2026-11-28 | Multi-day evidence | Spaced Conventional Commits for +7% | Cursor Agent | "plan commits next days… automate" | queue + LaunchAgent + day payloads | `scripts/multiday/*`, `docs/07_*` | Honest dates only; no backdates | — | Automation installed |

## Recording session stubs (fill when videos land)

| Date | Recording file | Prompt # shown | Human takeaway |
|------|----------------|----------------|----------------|
| TBD | `01_Architecture_AI_Planning.mp4` | #01–#02 | |
| TBD | `02_GroceryItem_Model_AI.mp4` | #03 | |
| TBD | `03_AddItem_Form_AI.mp4` | #04 | |
| TBD | `04_Persistence_Debugging_AI.mp4` | #05 | |
| TBD | `05_Final_Code_Review_AI.mp4` | indoor honesty + rejects | |

## Notes for continuous updates

After each teammate coding session: append a row, attach Prompt #, commit with Conventional Commit message, and drop recording filename into [`recordings/README.md`](recordings/README.md).
