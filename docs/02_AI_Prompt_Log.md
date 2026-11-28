# AI Prompt & Conversation Log

**AI tools used:** Cursor (Composer / Agent), Figma MCP, 21st.dev MCP (inspiration only), design-taste-frontend / stitch-design-taste skills  

Do not backfill fake prompts. Entries below reflect this build session.

---

## Prompt #01

| Field | Value |
|-------|-------|
| **Date** | 2026-11-28 |
| **AI tool** | Cursor Agent |
| **Feature/task** | Persistence architecture options |
| **Exact prompt** | "What is the best way to persist a grocery list on iOS for a class project? Compare Core Data, SwiftData, Firebase, CloudKit, and JSON in the Documents directory." |
| **AI response (summary)** | Recommended SwiftData or Core Data for type-safe persistence; also offered Firebase Auth + Firestore for sync; CloudKit for Apple-native sync; JSON as a simple alternative. |
| **What we did** | **Rejected** SwiftData / Core Data / Firebase / CloudKit. |
| **Reflection** | Our approved proposal requires offline local storage without accounts. JSON in Documents is simpler, easier to defend in code review, and matches the Architecture doc. Over-engineering would hurt the +7% “human judgment” evidence. |

---

## Prompt #02

| Field | Value |
|-------|-------|
| **Date** | 2026-11-28 |
| **AI tool** | Cursor + stitch-design-taste / design-taste-frontend |
| **Feature/task** | Design system for GroceryList |
| **Exact prompt** | "Use the taste / stitch-design-taste skill to produce a DESIGN.md for a simple SwiftUI grocery list utility app. Dial variance 3, motion 4, density 5. Emerald accent. No landing-page hero." |
| **AI response** | Full DESIGN.md with zinc neutrals, emerald `#059669`, SF Pro, spring list animations, empty-state rules, banned purple/neon. |
| **What we did** | **Accepted with modification** — kept tokens; mapped Framer/Tailwind ideas to SwiftUI `AppTheme` and Asset Catalog AccentColor. |
| **Reflection** | Taste skill is web-first; we translated principles instead of building React. |

---

## Prompt #03

| Field | Value |
|-------|-------|
| **Date** | 2026-11-28 |
| **AI tool** | Cursor + Figma MCP |
| **Feature/task** | AI-assisted design / wireframes + user flow |
| **Exact prompt** | "Create GroceryList wireframes (Main List, Add/Edit, Empty State) and a FigJam user-flow diagram for BUS 4006." |
| **AI response** | Created Figma file `PJpE0sdPBTJu6hEsfj3p0r` and FigJam board `SCMvefkxwp0IDjQ3pkZk8f`. |
| **What we did** | **Accepted** as Architecture §C/§D artifacts; exported text backups for PDF submission. |
| **Reflection** | Satisfies AI-assisted design evidence; screens stay simple per assignment. |

---

## Prompt #04

| Field | Value |
|-------|-------|
| **Date** | 2026-11-28 |
| **AI tool** | Cursor Agent |
| **Feature/task** | GroceryItem model |
| **Exact prompt** | "Create a Swift GroceryItem model that supports Codable and Identifiable with id, name, category, quantity, isCompleted." |
| **AI response** | Struct with String category field initially in draft discussions. |
| **What we did** | **Modified** — category is `GroceryCategory` enum, not `String`. |
| **Reflection** | Enum prevents duplicate/inconsistent categories as required by the proposal. |

---

## Prompt #05

| Field | Value |
|-------|-------|
| **Date** | 2026-11-28 |
| **AI tool** | Cursor Agent |
| **Feature/task** | Observable store + list UI |
| **Exact prompt** | "Help design an @Observable GroceryStore and SwiftUI NavigationStack list grouped by category with a Completed section." |
| **AI response** | Store with CRUD, grouping helpers, ContentView sections, swipe actions. |
| **What we did** | **Accepted with modification** — simplified animations; used confirmationDialog; accessibility labels added manually. |
| **Reflection** | Kept store small; avoided generic over-architecture. |

---

## Prompt #06

| Field | Value |
|-------|-------|
| **Date** | 2026-11-28 |
| **AI tool** | Cursor Agent |
| **Feature/task** | Add/Edit form |
| **Exact prompt** | "Create only the Add Item form as a SwiftUI sheet Form with TextField, category Picker, quantity Stepper, Cancel/Save. Save disabled when name blank. Reuse for edit." |
| **AI response** | `AddEditItemView` with Mode enum add/edit. |
| **What we did** | **Accepted** — preload on edit verified; validation kept. |
| **Reflection** | Small scoped prompt matched professor’s iterative AI guidance. |

---

## Prompt #07

| Field | Value |
|-------|-------|
| **Date** | 2026-11-28 |
| **AI tool** | Cursor Agent |
| **Feature/task** | JSON persistence |
| **Exact prompt** | "Review persistence: encode [GroceryItem] as JSON in Documents. What should happen if no file exists on first launch?" |
| **AI response** | Return empty array when file missing; use atomic writes; optionally handle decode errors. |
| **What we did** | **Accepted** — `GroceryPersistence.load()` returns `[]` if missing/corrupt. |
| **Reflection** | Matches proposal; safe for first launch and corrupt files. |

---

## Prompt #08

| Field | Value |
|-------|-------|
| **Date** | 2026-11-28 |
| **AI tool** | 21st.dev MCP (`search`) |
| **Feature/task** | Empty-state inspiration |
| **Exact prompt** | search: "grocery list empty state ios checklist" |
| **AI response** | Metadata for empty-state kits (React/shadcn). |
| **What we did** | **Modified heavily** — composition idea only; implemented `EmptyStateView` with SF Symbol `cart` in SwiftUI. Did not paste React. |
| **Reflection** | Correct use of free inspiration MCP without wrong stack contamination. |

---

## Prompt #09

| Field | Value |
|-------|-------|
| **Date** | 2026-11-28 |
| **AI tool** | Cursor + design-taste-frontend |
| **Feature/task** | UI polish + 3D motion |
| **Exact prompt** | "Make the app prettier, add 3D animations, use the taste skill." |
| **AI response** | Ambient canvas, glass outstanding chip, category SF Symbols, empty-state 3D float, Y-axis completion flip, spring list transitions; dials motion→7. |
| **What we did** | **Accepted with modification** — kept utility list structure (no web/React rewrite); honored Reduce Motion; avoided purple/neon. |
| **Reflection** | Taste principles mapped to SwiftUI `rotation3DEffect` / springs instead of Framer Motion. |

---

## Prompt #10

| Field | Value |
|-------|-------|
| **Date** | 2026-11-28 |
| **AI tool** | Cursor Agent |
| **Feature/task** | Waves A–C: search, share, undo, favorites, notes, multi-list, trip mode, onboarding, premium UI |
| **Exact prompt** | "add everythign at once, and make it look even prettier, it is too basic" |
| **AI response (summary)** | Expanded models (`ShoppingList`, notes/favorites), `AppSnapshot` v2 + legacy migration, full store APIs, redesigned screens (ambient background, glass cards, progress ring, onboarding, trip mode, lists manager, share sheet, undo toast). |
| **What we did** | **Accepted** stretch features that stay offline/local; skipped CloudKit/barcode/recipes. Built & verified on iPhone 18 Pro Simulator. |
| **Reflection** | Shipping the whole stretch pack in one pass risked scope creep; we kept JSON-only persistence and translated Motion/21st patterns into SwiftUI instead of adding web deps. |

---

## Prompt #11

| Field | Value |
|-------|-------|
| **Date** | 2026-11-28 |
| **AI tool** | Cursor Agent |
| **Feature/task** | Remaining Wave C polish + Wave D stretch (no CloudKit) |
| **Exact prompt** | "do the next ones" |
| **AI response (summary)** | App icon; quantity chips; aisle sort; swipe-right complete + tilt; recipe expander; offline barcode catalog + camera scanner with manual/demo fallback; trip celebration. |
| **What we did** | **Accepted** local recipes + barcode suggest; **Rejected** CloudKit (still contradicts no-cloud proposal). Skipped full WidgetKit / Live Activity targets (pbxproj complexity) — leftover count remains in-app via progress hero. |
| **Reflection** | Stretch stays defendable: recipes and barcodes are offline, documented in How-To, and do not require accounts. |

---

## Prompt #12

| Field | Value |
|-------|-------|
| **Date** | 2026-11-28 |
| **AI tool** | Cursor Agent |
| **Feature/task** | In-app grocery market map |
| **Exact prompt** | "what if we added a map for whatever grocery market they are? lets do that, (inside grocery)" |
| **AI response (summary)** | MapKit sheet: nearby MKLocalSearch for grocery markets, pin preferred store locally, directions via Apple Maps; location when-in-use; Humber fallback region for Simulator. |
| **What we did** | **Accepted** — kept offline preference in `grocery_app.json`; no cloud places API. |
| **Reflection** | Map is still class-safe: Apple MapKit + local preferred pin, not a custom backend. |

---

## Prompt #13

| Field | Value |
|-------|-------|
| **Date** | 2026-11-28 |
| **AI tool** | Cursor Agent |
| **Feature/task** | In-store aisle floor map (not city MapKit) |
| **Exact prompt** | "no I mean inside the store map" |
| **AI response (summary)** | Schematic supermarket floor plan: aisles mapped to categories, live item counts, walk-order path, tap aisle to check off; outdoor market directions kept secondary. |
| **What we did** | **Accepted** — corrected prior outdoor-map interpretation; primary chip is now in-store map. |
| **Reflection** | Real indoor positioning needs beacons/vendor maps; a category floor schematic is honest, useful for Trip mode, and defendable for BUS 4006. |

---

## Prompt #14

| Field | Value |
|-------|-------|
| **Date** | 2026-11-28 |
| **AI tool** | Cursor Agent |
| **Feature/task** | Google-Maps-style indoor store navigation |
| **Exact prompt** | "no I mean the actual map inside the store, as if it was a google maps but inside the store" |
| **AI response (summary)** | Zoom/pan indoor canvas map with corridor graph, blue route polyline, walking puck, turn-by-turn sheet, aisle pins; not real GPS indoor (no venue tiles). |
| **What we did** | **Accepted** schematic indoor nav that *feels* like Maps; documented honesty about no Google Indoor / beacon positioning. |
| **Reflection** | True Google Indoor needs licensed venue maps; pathfinding + blue route is the defendable class-project equivalent. |
