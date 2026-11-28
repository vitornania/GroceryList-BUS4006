# GroceryList Design System

**Source:** Adapted from `stitch-design-taste` / `design-taste-frontend` for a native SwiftUI utility app (not a marketing site).

## Configuration Dials

| Dial | Level | Rationale |
|------|-------|-----------|
| **Variance** | `4` | Still a clear list UI, with ambient depth and section iconography |
| **Motion** | `7` | Spring list transitions, empty-state 3D float, completion Y-axis flip |
| **Density** | `5` | Daily-app spacing for shopping on a phone |
| **Creativity** | `5` | Soft glass outstanding chip + composed empty state; no landing-page hero |

## Visual Atmosphere

Quiet, trustworthy grocery companion. Zinc/slate neutrals with a single emerald accent that signals "fresh / done." Feels like a native iOS list tool, not a SaaS landing page.

## Color Palette (SwiftUI / Asset Catalog)

| Token | Hex | Role |
|-------|-----|------|
| Canvas | `#F4F4F5` (light) / `#18181B` (dark) | Screen background |
| Surface | `#FFFFFF` / `#27272A` | List rows, form sheets |
| Ink | `#18181B` / `#FAFAFA` | Primary text — never pure `#000000` |
| Secondary | `#71717A` | Quantity, metadata, muted completed text |
| Border | `#E4E4E7` / `#3F3F46` | Separators |
| Accent Emerald | `#059669` | Primary actions, checkmarks, outstanding badge |
| Danger | `#E11D48` | Destructive confirms only |

### Banned

- Purple / violet neon / AI-glow aesthetics
- Pure black `#000000`
- Multiple competing accents
- Oversaturated gradients on text

## Typography

- **Family:** SF Pro (system) — do not ship Inter or web font stacks in iOS
- **Title:** `.largeTitle` / `.title2` semibold for navigation
- **Row name:** `.body` medium
- **Quantity / meta:** `.subheadline` secondary
- **Completed:** same size with strikethrough + secondary color
- Numbers (quantity, outstanding count): SF Pro Rounded or monospaced digit where helpful

## Components

### Navigation
- `NavigationStack` title: **GroceryList**
- Trailing: Add (`plus`) + Menu (Clear Completed, Clear All)

### List rows
- Leading completion indicator (circle / checkmark.circle.fill in Accent)
- Name + quantity if `> 1`
- Swipe: Edit, Delete
- Tap row: toggle completion
- No card chrome around rows — use native `List` sections

### Add / Edit sheet
- `Form` with label-above fields
- TextField name, Picker category, Stepper quantity (1…99)
- Save disabled when name trimmed is empty
- Cancel + Save in toolbar

### Empty state
- SF Symbol: `cart` (large, secondary)
- Headline: "Your list is empty"
- Body: "Tap + to add your first grocery item."
- Inspired by 21st.dev empty-state composition patterns; implemented in SwiftUI only

### Confirmations
- Native `.confirmationDialog` for Clear Completed / Clear All

## Motion (SwiftUI)

- List mutations: `withAnimation(.spring(response: 0.35, dampingFraction: 0.86))`
- Completion: opacity + strikethrough transition
- Respect `accessibilityReduceMotion` — fall back to instant updates
- **No** continuous pulse/float loops; **no** Framer Motion / web animation libraries

## Light / Dark

All semantic colors must resolve for both appearances. Prefer Asset Catalog dynamic colors or `Color(uiColor:)` adaptive definitions in `AppTheme`.

## Accessibility

- VoiceOver labels on Add, Menu, completion toggle, quantity stepper
- Dynamic Type supported via system text styles
- Contrast: Accent Emerald on Canvas meets readable button contrast
