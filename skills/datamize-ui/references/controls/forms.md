# Forms

Status: decided 2026-12-15. Reference implementations: Misameach `src/components/ui/field.tsx` (Field, FieldGroup, FieldLabel, FieldError), `src/components/ui/input.tsx`, `src/app/join/volunteer/page.tsx` (multi-step form); Tru-Optic `src/pages/settings/ProfilePage.tsx` (simple card form).

## Which control to use

See `select.md` for dropdowns and list pickers in forms. This file covers layout, labels, errors and spacing — not which picker goes where.

## Field height

- Text inputs and single-select triggers: `h-9` on mouse (36px), `h-11` on touch (44px) via `pointer-coarse:h-11`.
- Textareas: `min-h-24` (96px, roughly four lines). No max height by default; long fields grow with content.
- These sizes match `buttons.md` so a field and a button on the same line are the same height.

## Labels

- Every visible field has a `<label>` linked by `htmlFor` / `id`. Screen readers must hear the label before the control.
- 14px (`text-sm`), `font-medium`, same colour as body text. No uppercase, no colon after the label.
- Label sits above the field (vertical layout) by default. Side-by-side (horizontal) only when the form is short and wide — settings pages, single-line toggles.
- Placeholder text is NOT a substitute for a label. Placeholders show an example value ("Jane") or format hint ("MM/DD/YYYY"), never the field's name.
- Labels that toggle a control are tap targets — use `tap-target` (36px on mouse, 44px on touch).
- **Chip groups and radio groups:** use a `<label>` or `<legend>` with the question text, linked by `aria-labelledby` to the group. A bare `<p>` is not enough for screen readers. Required/optional markers go after this label text, same as any field.

## Required and optional markers

- When most fields are required: mark the optional ones with `(optional)` in muted text after the label. No asterisk.
- When most fields are optional: mark the required ones with a red `*` after the label, and add `aria-required="true"` to the input.
- Never mix both markers in the same form.
- A short note above the submit button: "Fields marked * are required" or "All fields are required unless marked optional." The note sits right-aligned in muted text with the same spacing as between fields (`mt-5` / 20px above it) so it doesn't crowd the last field.

## Spacing

- Between label and its field: `gap-2` (8px) — set by the `Field` component's vertical layout.
- Between fields (label-to-label): `gap-5` (20px) in a `FieldGroup`, or `gap-4` (16px) inside a tight card.
- Between form sections (groups of related fields): `gap-8` (32px) or a visible `Separator`.
- Side-by-side fields on desktop: `grid grid-cols-2 gap-3` with `grid-cols-1` on mobile so fields stack.

## Sections and fieldsets

- Group related fields under a `<fieldset>` with a `<legend>` (Misameach's `FieldSet` / `FieldLegend`).
- Legend: 16px (`text-base`), `font-medium`. It is a section header inside the form, not a page heading.
- Multi-step forms: one section per step. Show a step indicator (Misameach's `StepProgress`). Each step validates its own fields before allowing "Next". The step heading serves as the legend — no separate `<fieldset>` needed inside each step.

## Errors

- Inline errors appear directly below the field, in `text-sm text-destructive` (Misameach's `FieldError`).
- The field gets `aria-invalid="true"` and a red border (`border-destructive`) plus a faint red ring (`ring-destructive/20`).
- Show errors on blur or on submit — not while the user is still typing. Every required field must show its inline error when the user leaves it empty, so the disabled submit button is always explained by visible messages.
- An error summary at the top of the form (or the current step) lists all errors with links to each field. The summary gets `role="alert"` so screen readers announce it.
- Error text is a short sentence: "Enter a room name." / "First name is required." not "Error: this field is required."

## Disabled fields

- `opacity-50`, `cursor-not-allowed`, `pointer-events-none`. Same as `states.md` disabled rule.
- If a field is disabled because of another field's value, say why in a `FieldDescription` below the label.

## Form actions (buttons)

- Primary action on the right: "Save", "Submit", "Next". Secondary on the left: "Cancel", "Back".
- On mobile: buttons are full-width, stacked, primary on top.
- Use the `cta` variant only for the final submit action ("Send application", "Book", "Save"). Navigation buttons ("Continue", "Next", "Back") use `default`. Use `default` for submit buttons inside cards or dialogs too.
- Disable the submit button while the form is saving. Show a spinner inside the button, not a separate loading indicator.

## Responsive layout

- Desktop (≥ `md`): two-column grid for short fields (first/last name, gender/birth date). Long fields (address, comments) span the full width. Short related fields that belong together (city/state/zip) may stay side-by-side on phones if they fit.
- Phone (< `md`): fields stack in one column, except short related groups (city/state/zip) that stay on one line.
- A form inside a card: `max-w-lg mx-auto` on desktop to prevent the form from stretching too wide.

## Toasts and success feedback

- After a successful save: a toast (`sonner`) with a short message ("Profile updated."). Green or default style.
- After a failed save: a destructive toast for simple forms. For multi-step forms, an inline error box with `role="alert"` at the top of the current step — a toast that disappears is too easy to miss after filling three pages.
- Do NOT use toasts for validation errors — those go inline below each field.

## Dialogs and modals containing forms

- The dialog panel needs `overflow-hidden` so scrolled content clips to the panel's border radius. Without it, corners show rectangular edges on scroll.
- Section spacing inside a dialog form is the same as any form: `gap-8` (32px) between sections.
- The submit button uses `default` variant inside dialogs (see "Form actions" above). `cta` is only for the page-level primary action, never inside a dialog or modal.

## Chip height in forms

- Choice chips use `h-9 pointer-coarse:h-11`, same as buttons and inputs. This keeps them compact on desktop (36px) and touch-friendly on mobile (44px).
- This applies in forms, dialogs and anywhere chips are used alongside a submit button. Hardcoded `h-11` without `pointer-coarse:` is a bug.

## Form section consistency

- Each section's inner gap (heading to content) should be consistent: `gap-3` (12px). Do not mix `gap-2` and `gap-3` across sections in the same form.
- The form's outer gap between sections: `gap-8` (32px). Using `gap-6` (24px) makes sections feel cramped.

## Submit button label

- The submit button text should describe the action ("Save", "Create event"), not describe what's missing ("Fill in where and when").
- **Disable the submit button until the form is valid.** Inline validation messages under each field (`FieldError`) already tell the user what to fix — no tooltip on the disabled button is needed or wanted. The disabled state plus the red inline messages are enough.
- No tooltip, no title attribute, no popover on the disabled submit button. If the user can see red messages, they know why Save is greyed out.
- When the button shows contextual info (date, time), keep the action word first: "Save · Wed, Dec 16 10:00 – 11:00".

## Long person/item lists in forms

- When a form has a list of people (or any selectable items) that can grow beyond ~5 entries, show a **search input** at the top instead of dumping the full list.
- Default state: the search field with a placeholder ("Type a name to search"). No list visible until the user types.
- As the user types, filter results appear below the input. Each result row keeps the same action buttons (Ask / Assign, or whatever applies).
- If the total list is 5 or fewer, show all items directly — no search needed.
- On mobile: search input and filtered results are full-width. Action buttons stay compact (`text-sm`, `h-9 pointer-coarse:h-11`).
- The search field has a **visible label** ("Search volunteers"), linked with `htmlFor` / `id`. The placeholder ("Type a name to search") is an example of use, not the label.
- No match: the text `No one matches "{query}".` (straight quotes, the user's text as typed), with a `Clear search` action next to it (`ghost` button). It empties the field and returns to the default state with no list. For items that are not people, use the same sentence with the list's own noun ("No rooms match "{query}".").
- The search filters client-side when the full list is already loaded. For large lists (100+), use server-side search with debounced input (300ms).

## Form audit checklist

When reviewing a form against datamize-ui, check every item below. A form that fails any of these is not ready.

1. **Required markers** — every required field has `*` or the optional fields say `(optional)`. Never both in the same form. (line 26-29)
2. **Visible labels** — every field has a `<label>` linked by `htmlFor`/`id`. Chip groups and radio groups have a `<legend>` or `aria-labelledby`. No field relies on placeholder alone. (line 17-22)
3. **Blur validation** — leaving a required field empty shows an inline error below it immediately (not on keystroke, not only on submit). (line 48)
4. **Submit disabled until valid** — the submit button is disabled when any required field is empty or invalid. (line 95-96)
5. **No tooltip on disabled submit** — no `title`, no tooltip, no popover on the disabled button. The inline errors explain why. (line 96-97)
6. **Button label is the action** — "Save", "Create event", "Book" — not "Pick a day" or "Fill in the fields". (line 94)
7. **Cancel button present** — every form in a dialog or overlay has Cancel on the left. (line 59)
8. **Error text is a sentence** — "Enter a room name." not "Error: required". (line 50)
