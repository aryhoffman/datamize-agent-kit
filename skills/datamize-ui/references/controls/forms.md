# Forms

Status: decided 2026-12-15, extended 2026-12-31 (reserve space for blur errors), 2027-01-01 (enabled submit reveals every error and focuses the first).

## Contents

- Which control to use
- Field height
- Labels
- Required and optional markers
- Spacing
- Sections and fieldsets
- Errors
- Disabled fields
- Form actions (buttons)
- Responsive layout
- Toasts and success feedback
- Dialogs and modals containing forms
- Chip height in forms
- Form section consistency
- Submit button label
- Create and edit forms match
- Long person/item lists in forms

## Which control to use

See `select.md` for dropdowns and list pickers in forms. This file covers layout, labels, errors and spacing — not which picker goes where.

## Field height

- Text inputs and single-select triggers: 36px high with a mouse, 44px with a coarse (touch) pointer.
- Textareas: at least 96px high (roughly four lines). No max height by default; long fields grow with content.
- These sizes match `buttons.md` so a field and a button on the same line are the same height.

## Labels

- Every visible field has a `<label>` linked by `htmlFor` / `id`. Screen readers must hear the label before the control.
- 14px, medium weight, same colour as body text. No uppercase, no colon after the label.
- Label sits above the field (vertical layout) by default. Side-by-side (horizontal) only when the form is short and wide — settings pages, single-line toggles.
- Placeholder text is NOT a substitute for a label. Placeholders show an example value ("Jane") or format hint ("MM/DD/YYYY"), never the field's name.
- Labels that toggle a control are tap targets — use `tap-target` (36px on mouse, 44px on touch).
- **Chip groups and radio groups:** use a `<label>` or `<legend>` with the question text, linked by `aria-labelledby` to the group. A bare `<p>` is not enough for screen readers. Required/optional markers go after this label text, same as any field.

## Required and optional markers

- When most fields are required: mark the optional ones with `(optional)` in muted text after the label. No asterisk.
- When most fields are optional: mark the required ones with a red `*` after the label, and add `aria-required="true"` to the input.
- Never mix both markers in the same form.
- A short note above the submit button: "Fields marked * are required" or "All fields are required unless marked optional."

## Spacing

- Between label and its field: 8px, set by the app's field component.
- Between fields (label-to-label): 20px, or 16px inside a tight card.
- Between form sections (groups of related fields): 32px, or a visible separator line.
- Side-by-side fields on desktop: two columns 12px apart; one column on phones, so fields stack.

## Sections and fieldsets

- Group related fields under a `<fieldset>` with a `<legend>` (the app's fieldset and legend components).
- Legend: 16px, medium weight. It is a section header inside the form, not a page heading.
- Multi-step forms: one section per step. Show a step indicator. Each step validates its own fields before allowing "Next". The step heading serves as the legend — no separate `<fieldset>` needed inside each step.

## Errors

- Inline errors appear directly below the field, in 14px `destructive` text.
- The field gets `aria-invalid="true"` and a `destructive` border plus a faint ring in `destructive` at 20%.
- Show errors on blur or on submit — not while the user is still typing.
- **Reserve the error's space.** Keep the line below each field present whether or not an error shows (render the error container always, or give it a `min-height`), so revealing a message on blur never shifts the fields below it. Without this the first click after a blur can land on the wrong control, because the page moves under the pointer. On a narrow (phone) layout reserve two lines where a message can wrap. Where this reserved space pushes fields past the 20px between-fields spacing, that is an accepted trade — a stable click target wins.
- Border and message always agree: never a message with a neutral border, never a `destructive` border with no message. Collapse submit-time and blur-time into one value that drives `aria-invalid`, the `data-invalid` border and the message together.
- An error summary at the top of the form (or the current step) lists all errors with links to each field. The summary gets `role="alert"` so screen readers announce it.
- **Keep the submit button enabled; reveal everything on a submit attempt.** Never disable the submit button because the form is invalid — disable it only while the save is in flight (see "Form actions" and "Submit button label"). When the user attempts to submit — clicking the button, or pressing Enter in a text field — mark every required field touched so all errors reveal at once, then move focus to the first invalid control in DOM order (the control itself, not the error summary). A submit button disabled for being invalid is an anti-pattern (NNg, GOV.UK Design System): the user's one obvious action explains nothing, forcing them to tab through the form to discover what is required.
- **Groups with no single input** (chip groups, radio groups, checkbox sets, a time grid or day-tile picker) show errors the same way as a field: the `destructive` border plus faint ring, the reserved message line, and the group counts as touched on a submit attempt. Link the group to its message with `aria-describedby`, and label it per "Labels". The ring around a group must take **no layout space** (use an inset/box-shadow ring, not a border that adds width), so revealing it never moves the chips or the fields below.
- **A control taller than the viewport** (such as a long exact-times grid) puts its error message *above* the control, not below — otherwise focusing the control's first cell scrolls the message off screen. This is the one exception to "errors appear directly below the field".
- Error text is a short sentence: "First name is required." not "Error: this field is required."

## Disabled fields

- 50% opacity, the not-allowed cursor, and no pointer events. Same as the `states.md` disabled rule.
- If a field is disabled because of another field's value, say why in a description line below the label.

## Form actions (buttons)

- Primary action on the right: "Save", "Submit", "Next". Secondary on the left: "Cancel", "Back".
- On mobile: buttons are full-width, stacked, primary on top.
- Use the `cta` variant only for the final submit action ("Send application", "Book", "Save"). Navigation buttons ("Continue", "Next", "Back") use `default`. Use `default` for submit buttons inside cards or dialogs too.
- Disable the submit button while the form is saving. Show a spinner inside the button, not a separate loading indicator.

## Responsive layout

- Desktop (≥ `md`): two-column grid for short fields (first/last name, gender/birth date). Long fields (address, comments) span the full width. Short related fields that belong together (city/state/zip) may stay side-by-side on phones if they fit.
- Phone (< `md`): fields stack in one column, except short related groups (city/state/zip) that stay on one line.

### Mixed-height field rows

When a row pairs controls of different heights — a text input next to choice chips, a date input next to a toggle group, or an input next to radio cards — align by the **label baseline**, not the control centre:

- Align the row's fields to the top (not centred), so every field anchors to the top.
- Keep labels at the same font size and weight across columns so baselines match.
- The taller control (chips, radio cards) will extend below the shorter one — that is correct. Do not vertically centre or stretch the shorter input to compensate.
- **Choice chips** must use the same height as the app's text input (36px, 44px on touch). A pill shape is fine — the alignment comes from matching height, not shape.
- **Fieldset legend spacing**: a `<legend>` inside a flex `<fieldset>` does not receive the fieldset's `gap`. When a legend labels a chip group, add an explicit 8px bottom margin to the legend so the gap between label and chips matches the gap between a regular `<label>` and its `<input>`. Without this, chips press against their label while adjacent inputs have correct spacing, breaking row alignment.
- **Choice tiles** (title + detail text, two-column grid) are intentionally taller (at least 56px). They belong on their own row, never beside a text input.
- On mobile where the row stacks, height differences disappear — no extra rule needed.
- A form inside a card: at most 512px wide and centred on desktop, so it doesn't stretch too wide.

## Toasts and success feedback

- After a successful save: a toast (`sonner`) with a short message ("Profile updated."). Green or default style.
- After a failed save: a destructive toast for simple forms. For multi-step forms, an inline error box with `role="alert"` at the top of the current step — a toast that disappears is too easy to miss after filling three pages.
- Do NOT use toasts for validation errors — those go inline below each field.

## Dialogs and modals containing forms

- The dialog panel needs `overflow-hidden` so scrolled content clips to the panel's border radius. Without it, corners show rectangular edges on scroll.
- Section spacing inside a dialog form is the same as any form: 32px between sections.
- The submit button uses `default` variant inside dialogs (see "Form actions" above). `cta` is only for the page-level primary action, never inside a dialog or modal.

## Chip height in forms

- Choice chips are 36px high (44px on touch), the same as buttons and inputs. This keeps them compact on desktop (36px) and touch-friendly on mobile (44px).
- This applies in forms, dialogs and anywhere chips are used alongside a submit button. A fixed 44px height that ignores the pointer type is a bug.

## Form section consistency

- Each section's inner gap (heading to content) should be consistent: 12px. Do not mix 8px and 12px across sections in the same form.
- The form's outer gap between sections: 32px. 24px makes sections feel cramped.

## Submit button label

- The submit button text should describe the action ("Save", "Create event"), not describe what's missing ("Fill in where and when"). Keep the button enabled even when the form is invalid — on a submit attempt it reveals every error and focuses the first invalid control (see "Errors"); disable it only while saving. Don't change the label to explain why.
- When the button shows contextual info (date, time), keep the action word first: "Save · Wed, Dec 16 10:00 – 11:00".

## Create and edit forms match

- When one screen **creates** an entity and another **edits** it, both enforce the **same required fields and the same save-gating**. A field that blocks the create form from saving must block the edit form too, with the same border, message and focus behaviour. A difference is a bug unless it is written down in `docs/DESIGN_DECISIONS.md`.
- **Don't hand-roll a second form.** Create and edit share one form component, or at least one shared validation function (e.g. a single `isReady(values)` both call), so the rules can't drift. See `datamize-app-architecture` ("Create and edit share one form and its validation").
- This gap is **invisible on a screen** — a missing validation shows nothing, and the edit form looks fine while it quietly accepts input the create form rejects. You find it by reading both forms and diffing their required-field checks, not by looking at either one. When building, auditing or reviewing an entity's forms, list the create and edit forms side by side and compare their gates.

## Long person/item lists in forms

- When a form has a list of people (or any selectable items) that can grow beyond ~5 entries, show a **search input** at the top instead of dumping the full list.
- Default state: the search field with a placeholder ("Type a name to search"). No list visible until the user types.
- As the user types, filter results appear below the input. Each result row keeps the same action buttons (Ask / Assign, or whatever applies).
- If the total list is 5 or fewer, show all items directly — no search needed.
- On mobile: search input and filtered results are full-width. Action buttons stay compact (14px text, 36px high, 44px on touch).
- The search field has a **visible label** ("Search members"), linked with `htmlFor` / `id`. The placeholder ("Type a name to search") is an example of use, not the label.
- No match: the text `No one matches "{query}".` (straight quotes, the user's text as typed), with a `Clear search` action next to it (`ghost` button). It empties the field and returns to the default state with no list. For items that are not people, use the same sentence with the list's own noun ("No rooms match "{query}".").
- The search filters client-side when the full list is already loaded. For large lists (100+), use server-side search with debounced input (300ms).
