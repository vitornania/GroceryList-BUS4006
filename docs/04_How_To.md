# GroceryList — How-To Guide

## Requirements

- macOS (Apple Silicon or Intel)
- **Xcode 16+** (full Xcode from the Mac App Store — Command Line Tools alone are not enough)
- iOS 17+ Simulator **or** a compatible iPhone
- Git (optional, for cloning)

## How to open the project

1. Download or clone this repository.
2. Open `GroceryList/GroceryList.xcodeproj` in Xcode (double-click or File → Open).
3. Wait for Xcode to index Swift files.
4. In the scheme toolbar, select an **iPhone** simulator (e.g. iPhone 16).

## How to build

1. Select the GroceryList scheme.
2. Product → Build (⌘B).
3. Fix signing if prompted: Target → Signing & Capabilities → choose your Personal Team (free Apple ID works for Simulator).

## How to run

1. Product → Run (⌘R).
2. Wait for the Simulator to launch GroceryList.

## How to use GroceryList

| Action | How |
|--------|-----|
| Onboarding | First launch walks through 3 tips → **Start shopping** (or Skip) |
| Switch / manage lists | Toolbar list name → pick another list, rename, delete, or create |
| Add item | **Add item** → name, category, quantity, notes, favorite → **Save** |
| Edit item | Swipe left → pencil → change fields → **Save** |
| Delete item | Swipe left → trash (Undo toast appears) |
| Favorite | Swipe → star, or toggle in Add/Edit |
| Search | Type in the search field (name, notes, category) |
| Quick add | Tap a chip under **Quick add** (learned from past items) |
| Favorites strip | Tap a starred item chip to toggle complete |
| Complete item | Tap the row (3D flip check + haptics) |
| Trip mode | Hero **Trip mode** or menu → big taps, progress ring, Exit when done |
| Share list | Menu **…** → Share list → Messages / Mail / Notes |
| Add from recipe | Menu **…** → Add from recipe → tap a recipe (ingredients land on the active list) |
| Scan barcode | Menu **…** → Scan barcode → camera or demo UPC → **Add** |
| Indoor store map | Tap **Indoor map** chip (or Menu → In-store map) → pinch/zoom the floor, follow the blue route, **Start** for walk animation, check items off at each stop |
| Directions to a market | Menu → Directions to a market (outdoor MapKit) → pin a preferred store if you want Apple Maps driving directions |
| Trip → store map | In Trip mode, tap the grid icon for the in-store aisle map |
| Sort by aisle | Menu **…** → toggle aisle sort (category order + A–Z) |
| Swipe to complete | Swipe a row **right** (left still opens favorite / edit / delete) |
| Quantity shortcuts | Add/Edit → Quick chips 1 / 2 / 3 / 6 / 12 |
| Clear completed | Menu **…** → Clear completed |
| Persistence | Close and reopen — data stays in local `grocery_app.json` |

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `xcodebuild` / “requires Xcode” | Install full Xcode; run `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer` |
| Signing errors | Set Team under Signing; use Simulator if no paid developer account |
| Blank list after relaunch | Confirm app was not deleted from Simulator (deleting app wipes Documents) |
| Save button disabled | Enter a non-blank item name |
| Project won’t open | Open the `.xcodeproj` inside `GroceryList/`, not a random folder |

## Design / MCP setup (optional for teammates)

See [`MCP_SETUP.md`](MCP_SETUP.md) for Figma, 21st.dev, and Google Stitch connection notes.
