# MCP / Plugin Setup for GroceryList Design Work

## Verified (already connected in Cursor)

| Tool | Status | Use |
|------|--------|-----|
| **Figma MCP** | Verified — authenticated as `zeta` / `n01609463@humber.ca` | Wireframes, FigJam user-flow diagrams, design evidence for +7% |
| **21st.dev** | Verified — free tier (search/inspiration) | List/empty-state inspiration; translate patterns to SwiftUI — do not paste React |

## Required: Google Stitch MCP (free daily credits)

1. Open [Stitch](https://stitch.withgoogle.com) → Settings → Create API Key (key usually starts with `AQ`).
2. Copy [`.cursor/mcp.json.example`](../.cursor/mcp.json.example) to `~/.cursor/mcp.json` **or** merge the `stitch` block into your existing MCP config.
3. Replace `PASTE_STITCH_API_KEY_HERE` with your key. **Never commit the real key.**
4. Restart Cursor / reload MCP servers.
5. Pair with the `stitch-design-taste` skill + project [`DESIGN.md`](DESIGN.md) to generate screen mockups.

## Skip for this project

- **Canva Dev MCP** — Apps SDK docs, not wireframe canvases.
- **Higgsfield / generative video** — assignment needs screen recordings of AI coding, not promo AI video.

## How we used them on GroceryList

- Figma / FigJam: Main List, Add/Edit, Empty State wireframes + user-flow diagram (see Architecture doc).
- 21st.dev: searched empty-state patterns; adapted composition ideas into SwiftUI `EmptyStateView` (SF Symbol + CTA copy, no React).
- Stitch: optional polish mockups after `DESIGN.md` is locked (add key to enable).
