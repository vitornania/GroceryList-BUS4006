# Testing Checklist

Run on **Simulator** and, if possible, one physical iPhone. Check boxes as you go.

## Core (required)

- [ ] Cold launch shows onboarding once, then main list
- [ ] Add item (name required; blank Save disabled)
- [ ] Edit item via swipe → pencil
- [ ] Delete item via swipe → trash; Undo toast restores
- [ ] Toggle complete / uncomplete (tap + swipe-right)
- [ ] Categories group correctly
- [ ] Clear completed works; Undo restores
- [ ] Kill app → relaunch → data still there (`grocery_app.json`)

## Stretch — Waves A–C

- [ ] Search filters by name / notes / category
- [ ] Share list opens system share sheet with plain text
- [ ] Favorites strip + Quick add frequents
- [ ] Notes appear on rows and in Add/Edit
- [ ] Multi-list: create, rename, switch, delete (keep ≥1 list)
- [ ] Trip mode: big rows, progress ring, exit restores list
- [ ] Aisle sort toggle in `…` menu

## Stretch — Wave D + indoor

- [ ] Recipe picker adds ingredients (skips outstanding duplicates)
- [ ] Barcode: demo UPC suggests a product and Add works
- [ ] Indoor map opens full screen; pinch/zoom/pan works
- [ ] Indoor **Start** animates blue puck along route
- [ ] Checking off items updates route / next stop
- [ ] Outdoor “Directions to a market” still available from map menu

## Accessibility / polish

- [ ] Reduce Motion: no endless float / walker animation
- [ ] VoiceOver announces row name, category, quantity, favorite, completed state
- [ ] Indoor map Close / Start / outdoor map buttons have labels
- [ ] Dynamic Type does not clip primary buttons badly

## Build

- [ ] Product → Build succeeds
- [ ] Product → Run launches without crash
- [ ] `Executable/GroceryList.app` present in submission ZIP
