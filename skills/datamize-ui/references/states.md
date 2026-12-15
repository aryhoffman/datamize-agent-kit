# Interaction states (hover, pressed, focus, disabled)

Status: decided 2026-12-11. Applies to every control in every app. Values follow Tru-Optic (`src/components/ui/button.tsx`); only theme colours differ between apps.

## Hover

| Control family | Hover |
| --- | --- |
| Filled buttons (primary, destructive) | Fill 10% darker (`hover:bg-primary/90`, `hover:bg-destructive/90`) |
| Tinted buttons (secondary, soft destructive) | The tint one step stronger (e.g. `bg-destructive/10` → `bg-destructive/20`) |
| Outline and ghost buttons, filter pills, on/off pills, list and menu rows, unpicked chips | Full brand tint (`bg-accent`, text `text-accent-foreground`). Outlined items also get a slightly primary border (`border-primary/30`) |
| Whole table rows, calendar grid cells | Lighter brand tint (`bg-accent/60`) |
| Field boxes (text inputs, select boxes, form picker boxes) | Border only (`border-primary/30`), no fill |
| Links | Underline |

Brand tint = the theme's `--accent` (pale teal in Tru-Optic, pale gold in Misameach). Never grey (`bg-muted`) for hover.

## Rules for every control

- Pointer cursor on anything clickable.
- Colour changes fade over 150ms. Hover never changes size, spacing or layout.
- Pressed: a slight shrink (`active:scale-[0.98]`). No other pressed effect (no moving down).
- Disabled: 50% opacity, no hover, no pointer events.
- Hover is never the only way to see or reach something; touch screens have no hover.

## Keyboard focus

Separate from hover, shown only for keyboard use (`focus-visible`).
- Buttons, pills, chips, rows: 2px ring in the ring colour with a 2px offset (`focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2`).
- Field boxes (inputs, select boxes, form picker boxes): primary border plus a soft primary ring (`focus-visible:border-primary/50 focus-visible:ring-2 focus-visible:ring-primary/40`).
