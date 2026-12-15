# Buttons

Status: decided 2026-12-14. Hover, pressed, focus and disabled look: `states.md`.

## One size

- Every button is 36px tall with a mouse and 44px on touch, decided by pointer type (Tailwind `pointer-coarse:`), not by screen width or page type.
- Icon-only buttons are square at the same size (36px, 44px on touch) and always have an `aria-label`.
- There are no `sm`, `lg` or `xs` sizes, and no per-button height classes (`h-7`, `h-11`, `h-12`, `big`, `min-h-11`). If a button looks wrong at 36px, the layout around it is wrong; fix the layout.
- A button that looks like a button but is a link (`Link`) uses the same button styles, so it gets the same height and weight.
- A full-width button (a "Continue" under a form) is the same height, only wider.
- This matches the height of inputs, filter pills and pickers, so a row of mixed controls lines up.

## Not buttons (keep their own sizes)

- Chips and tiles: see `controls/select.md` §4.
- Navigation items (the sidebar "Your account" row) and whole-row links in lists.

## Variants

- Five: default (filled primary), outline, ghost, destructive and `cta`. Don't add one without asking.
- `cta` is the amber button (`--cta` token) for the one main action of a page or card ("Add room", "New event", "Book a visit", "Check in"). At most one per view. Same text weight as every other button, never bold. Approve, Continue and other primary actions use default.
- Use the variant's own look; never recolour a button per screen. A card-coloured or background-coloured button is `outline`.
- Buttons on a dark banner keep their light hover tint; this is the only allowed colour override.
- Raw `<button>` elements inside chips, grid cells and rows follow their own control's rules, not this file.

## Not decided yet

Which variant to use for what (one primary per view?), Save/Cancel order, label wording, loading state.

## Catch-up (Tru-Optic)

Its default is 40px and its small size 36px, with a few hand-set 28px and 32px buttons. Move to this rule when Tru-Optic is next touched.
