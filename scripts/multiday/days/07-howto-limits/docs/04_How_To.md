# GroceryList — How-To Guide

## Requirements

- macOS (Apple Silicon or Intel)
- **Xcode 16+** (full Xcode from the Mac App Store — Command Line Tools alone are not enough)
- iOS 17+ Simulator **or** a compatible iPhone
- Git (optional, for cloning)

## How to open the project

1. Download or clone this repository.
2. Open `GroceryList/GroceryList.xcodeproj` in Xcode.
3. Wait for indexing.
4. Pick an **iPhone** simulator (e.g. iPhone 18 Pro).

## How to build / run

1. Product → Build (⌘B) / Run (⌘R).
2. Signing: Target → Signing & Capabilities → Personal Team is fine for Simulator.

## How to use GroceryList

| Action | How |
|--------|-----|
| Onboarding | First launch → Continue / Skip |
| Switch lists | Toolbar list name |
| Add / edit / delete | Add item FAB; swipe left for actions; swipe right to complete |
| Search | Search field under the hero |
| Favorites / quick add | Chips under search |
| Trip mode | Hero button or `…` menu |
| Recipes | `…` → Add from recipe |
| Barcode | `…` → Scan barcode (demo UPCs work on Simulator) |
| Indoor map | **Indoor map** chip → pinch/zoom → **Start** for blue-route walk |
| Outdoor directions | Indoor map menu or `…` → Directions to a market |
| Share | `…` → Share list |
| Persistence | Kill & relaunch — data stays in Documents JSON |

## Indoor map — what it is / isn’t

| Is | Isn’t |
|----|-------|
| Schematic supermarket floor with corridor pathfinding | Licensed Google/Apple Indoor venue tiles |
| Blue route + turn-by-turn for *your* list categories | Live Bluetooth beacon positioning |
| Offline / local | A live feed of a real Loblaws CAD floor plan |

Say this in defense if asked.

## Multi-day commits

```bash
./scripts/multiday/run-day.sh           # apply today’s queued commit + push
./scripts/multiday/install-launchd.sh   # schedule ~10:00 daily
```

See [07_MultiDay_Commit_Plan.md](07_MultiDay_Commit_Plan.md).

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `xcodebuild` requires Xcode | Install full Xcode; `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer` |
| Signing errors | Set Team; use Simulator |
| Blank list after relaunch | Deleting the app wipes Documents |
| Indoor map feels empty | Add items first — route needs outstanding categories |
| Save disabled | Enter a non-blank name |
| LaunchAgent didn’t fire | Mac was off; run `run-day.sh` manually once |

## Design / MCP setup

See [`MCP_SETUP.md`](MCP_SETUP.md).
