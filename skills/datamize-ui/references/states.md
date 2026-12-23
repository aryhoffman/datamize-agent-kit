# Interaction states (hover, pressed, focus, disabled)

Status: decided 2026-12-11. Applies to every control in every app. Only theme colours differ between apps.

## Hover

| Control family | Hover |
| --- | --- |
| Filled buttons (primary, destructive) | Fill at 90% opacity (`primary` or `destructive`) |
| Tinted buttons (secondary, soft destructive) | The tint one step stronger (e.g. `destructive` at 10% → 20%) |
| Outline and ghost buttons, filter pills, on/off pills, list and menu rows, unpicked chips | Full brand tint (`accent` background, `accent-foreground` text). Outlined items also get a border in `primary` at 30% |
| Whole table rows, calendar grid cells | Lighter brand tint (`accent` at 60%) |
| Field boxes (text inputs, select boxes, form picker boxes) | Border only (`primary` at 30%), no fill |
| Links | Underline |

Brand tint = the theme's `--accent` (a pale tint of the brand colour). Never grey (`muted`) for hover.

## Rules for every control

- Pointer cursor on anything clickable.
- Colour changes fade over 150ms. Hover never changes size, spacing or layout.
- Pressed: a slight shrink to 98%. No other pressed effect (no moving down).
- Disabled: 50% opacity, no hover, no pointer events.
- Hover is never the only way to see or reach something; touch screens have no hover.

## Keyboard focus

Separate from hover, shown only for keyboard use (the browser's `:focus-visible`).
- Buttons, pills, chips, rows: 2px ring in the `ring` colour with a 2px offset.
- Field boxes (inputs, select boxes, form picker boxes): border in `primary` at 50% plus a 2px ring in `primary` at 40%.
