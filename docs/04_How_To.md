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
| Add item | Tap **+** → enter name, category, quantity → **Save** |
| Edit item | Swipe left → **Edit** (or open edit from swipe) → change fields → **Save** |
| Delete item | Swipe left → **Delete** |
| Change quantity | Edit item → Stepper |
| Complete item | Tap the row (moves to Completed; checkmark + strikethrough) |
| Uncomplete | Tap the completed row again |
| Clear completed | Menu **…** → Clear Completed → confirm |
| Clear all | Menu **…** → Clear All → confirm |
| Persistence | Close and reopen the app — list reloads from local JSON |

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
