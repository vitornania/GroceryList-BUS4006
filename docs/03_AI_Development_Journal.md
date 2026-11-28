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

## Notes for continuous updates

After each teammate coding session: append a row, attach Prompt #, commit with Conventional Commit message, and drop recording filename into [`recordings/README.md`](recordings/README.md).
