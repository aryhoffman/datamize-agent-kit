# Foundations: colour roles, radius, elevation, motion, layers, icons, theming

Status: decided (2026-12-21) (2026-12-17). Nothing here was decided for a specific app; it records the standard defaults so any Datamize app starts the same way. Type, spacing and category colours are decided in `tokens.md`; hover, pressed and focus looks are decided in `states.md`. Where an app already has a value for a role below, keep the app's value.

## Colour roles (theme tokens)

Components use roles, never raw colours. Each role has a `-foreground` partner for text on it. Apps change values in the theme file only.

| Role | Use |
|---|---|
| `background` / `foreground` | Page and body text |
| `card` | Card and panel surface |
| `muted` / `muted-foreground` | Quiet surfaces, secondary text (stays at 4.5:1) |
| `accent` | Brand tint for hover and selected (see `states.md`) |
| `primary` | Main action, links, focus ring colour |
| `cta` | The one main action of a page (`buttons.md`); maps to `primary` if the app has no accent |
| `destructive` | Delete, remove, errors |
| `success`, `warning`, `info` | Status colours for alerts, badges and toasts. Each has a pale tint (background) and a dark text colour at 4.5:1 |
| `border`, `input`, `ring` | Dividers, field borders, focus ring |

- Never use colour alone to carry meaning. Pair it with text or an icon (a red field also has an error line; a status badge has a word).
- Charts and data colours (when needed) come from a separate `--chart-1…n` set, not from status colours.
- Check every text/background pair at 4.5:1 (3:1 for large text and for icons or borders that carry meaning).

## Radius

| Element | Radius |
|---|---|
| Buttons, inputs, select boxes, pills | control radius (`--radius`) |
| Cards, panels, dialogs | one step larger (`--radius` + 4px) |
| Badges, chips, avatars | fully round |
| Table container | same as a card |

No other radii. One radius per element type across the app.

## Elevation

Separate surfaces with a border first, shadow second.

| Level | Look | Use |
|---|---|---|
| 0 | `border`, no shadow | Cards, sections, table container |
| 1 | small | Sticky bars, floating action |
| 2 | medium | Dropdown panels, popovers, tooltips |
| 3 | large | Dialogs, sheets |

Never put a shadow on a card that already has a border and sits on a flat page. Never nest shadows.

## Motion

- Colour and opacity changes: 150ms ease-out (`states.md`).
- Overlays (dialog, sheet, popover) open in 200ms and close in 150ms: fade plus a small slide or scale (at most 8px or 0.98). Accordions and expanding rows: 200ms.
- Motion shows where something came from or went to; never decoration. No looping animation except spinners and skeleton shimmer.
- Under `prefers-reduced-motion: reduce`, remove slides and scales and keep only fades (or nothing). Spinners stay.

## Layers (z-index)

One scale, defined as tokens; no other numbers in components.

| Layer | Value |
|---|---|
| Sticky headers and toolbars | 10 |
| Dropdowns, popovers, tooltips | 50 |
| Dialog overlay and content, sheets | 60 |
| Toasts | 70 |

Overlays render in a portal at the end of `body`, so a parent's `overflow` or stacking context never clips them.

## Breakpoints

Breakpoints are min-widths: `sm` 640px, `md` 768px, `lg` 1024px, `xl` 1280px. They mean:

| Breakpoint | Meaning |
|---|---|
| below `md` (768px) | Phone: tables become cards, side navigation becomes a menu, forms are one column |
| `md` to below `lg` | Tablet: two-column forms, side navigation collapsed |
| `lg` (1024px) and up | Desktop: full layout |

Check every screen at 390px, 768px and 1280px. Pointer type (the `pointer: coarse` media query), not width, decides control height (`buttons.md`).

## Icons

- One icon set per app, recorded in its design decisions. No mixing sets; no emoji as icons.
- Sizes: 16px in buttons, fields, rows and badges; 20px in navigation and page headers; larger only in empty states (32 to 40px, muted).
- Icons use `currentColor`, never their own colour.
- Decorative icons next to text get `aria-hidden`. An icon on its own is an icon button: it needs an `aria-label` (see `buttons.md`; a tooltip is fine, except on a chip's ×).
- Common meanings stay the same everywhere (trash = delete, pencil = edit, plus = add, X = close or remove, chevron = expand or navigate). Do not reuse one icon for two meanings.

## Theming and dark mode

- Dark mode is off by default. An app gets a dark theme only when the product owner asks.
- Everything is built on tokens, so a dark theme is a second set of token values under `.dark`, nothing else. If an app has no dark theme, do not write any dark-only styles.
- To add a dark theme: define a `.dark` value for every role above and for the category tokens (`tokens.md` already lists dark values), keep every pair at 4.5:1, soften elevation (borders over shadows), do not invert images, and test every screen again.
- Brand differs only in the theme file (colours, fonts, `--cta`, radius if the brand needs it). Layout, spacing, sizes and behaviour never change per app.
