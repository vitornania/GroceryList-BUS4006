#!/usr/bin/env bash
# Day 4: richer VoiceOver labels on list rows + indoor map chrome.
set -euo pipefail
ROOT="${ROOT:-$(cd "$(dirname "$0")/../../../.." && pwd)}"
python3 - <<'PY'
from pathlib import Path
import os

root = Path(os.environ["ROOT"])

row = root / "GroceryList/GroceryList/Views/GroceryItemRow.swift"
text = row.read_text()
old = '''        .accessibilityElement(children: .combine)
        .accessibilityLabel("\\(item.name), \\(item.category.rawValue)")
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Swipe right to complete, left for actions")'''
new = '''        .accessibilityElement(children: .combine)
        .accessibilityLabel(rowAccessibilityLabel)
        .accessibilityValue(item.isCompleted ? "Completed" : "Outstanding")
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Double tap to toggle. Swipe right to complete, left for favorite, edit, or delete.")'''
if old not in text:
    raise SystemExit("GroceryItemRow a11y block not found — already patched?")
text = text.replace(old, new, 1)
helper = '''
    private var rowAccessibilityLabel: String {
        var parts = [item.name, item.category.rawValue]
        if item.quantity > 1 { parts.append("quantity \\(item.quantity)") }
        if item.isFavorite { parts.append("favorite") }
        if !item.notes.isEmpty { parts.append("note \\(item.notes)") }
        if tripMode { parts.append("trip mode") }
        return parts.joined(separator: ", ")
    }
'''
if "rowAccessibilityLabel" not in text:
    # Insert helper before flipThenToggle
    anchor = "    private func flipThenToggle() {"
    if anchor not in text:
        raise SystemExit("flipThenToggle anchor missing")
    text = text.replace(anchor, helper + "\n" + anchor, 1)
row.write_text(text)
print("Patched GroceryItemRow.swift")

nav = root / "GroceryList/GroceryList/Views/IndoorNavMapView.swift"
ntext = nav.read_text()

# Close button
ntext2 = ntext.replace(
    '''            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.body.weight(.bold))
                    .foregroundStyle(Color(red: 0.24, green: 0.25, blue: 0.26))
                    .frame(width: 42, height: 42)
                    .background(.white, in: Circle())
                    .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
            }
            .buttonStyle(.plain)''',
    '''            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.body.weight(.bold))
                    .foregroundStyle(Color(red: 0.24, green: 0.25, blue: 0.26))
                    .frame(width: 42, height: 42)
                    .background(.white, in: Circle())
                    .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close indoor map")'''
)

ntext2 = ntext2.replace(
    '''            Button { showOutdoorMap = true } label: {
                Image(systemName: "map")
                    .font(.body.weight(.bold))
                    .foregroundStyle(Color(red: 0.24, green: 0.25, blue: 0.26))
                    .frame(width: 42, height: 42)
                    .background(.white, in: Circle())
                    .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
            }
            .buttonStyle(.plain)''',
    '''            Button { showOutdoorMap = true } label: {
                Image(systemName: "map")
                    .font(.body.weight(.bold))
                    .foregroundStyle(Color(red: 0.24, green: 0.25, blue: 0.26))
                    .frame(width: 42, height: 42)
                    .background(.white, in: Circle())
                    .shadow(color: .black.opacity(0.12), radius: 8, y: 3)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Outdoor directions to a market")'''
)

# Start button — add label after buttonStyle
old_start = '''                    Button(action: startNavigation) {
                        Label(isNavigating ? "Navigating…" : "Start", systemImage: "location.fill")
                            .font(.headline.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(red: 0.10, green: 0.45, blue: 0.91), in: Capsule())
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)'''
new_start = '''                    Button(action: startNavigation) {
                        Label(isNavigating ? "Navigating…" : "Start", systemImage: "location.fill")
                            .font(.headline.weight(.bold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(red: 0.10, green: 0.45, blue: 0.91), in: Capsule())
                            .foregroundStyle(.white)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isNavigating ? "Navigation in progress" : "Start indoor navigation")
                    .accessibilityHint("Animates the blue walker along the corridor route")'''
if old_start not in ntext2:
    raise SystemExit("Start button block not found")
ntext2 = ntext2.replace(old_start, new_start, 1)

# Mark-aisle-complete button
old_check = '''                    Button {
                        for item in store.items where !item.isCompleted && item.category == category {
                            store.toggleCompletion(id: item.id)
                        }
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.headline.weight(.bold))
                            .frame(width: 48, height: 48)
                            .background(Color(red: 0.90, green: 0.96, blue: 0.91), in: Circle())
                            .foregroundStyle(Color(red: 0.09, green: 0.50, blue: 0.22))
                    }
                    .buttonStyle(.plain)'''
new_check = '''                    Button {
                        for item in store.items where !item.isCompleted && item.category == category {
                            store.toggleCompletion(id: item.id)
                        }
                    } label: {
                        Image(systemName: "checkmark")
                            .font(.headline.weight(.bold))
                            .frame(width: 48, height: 48)
                            .background(Color(red: 0.90, green: 0.96, blue: 0.91), in: Circle())
                            .foregroundStyle(Color(red: 0.09, green: 0.50, blue: 0.22))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Mark all items in this aisle complete")'''
if old_check not in ntext2:
    raise SystemExit("Aisle complete button not found")
ntext2 = ntext2.replace(old_check, new_check, 1)

# Bottom sheet accessibility summary
if ".accessibilityElement(children: .contain)" not in ntext2:
    ntext2 = ntext2.replace(
        '''        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.white)
                .shadow(color: .black.opacity(0.16), radius: 20, y: -2)
        )
    }''',
        '''        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.white)
                .shadow(color: .black.opacity(0.16), radius: 20, y: -2)
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Turn-by-turn indoor navigation sheet")
    }''',
        1,
    )

nav.write_text(ntext2)
print("Patched IndoorNavMapView.swift")
PY
