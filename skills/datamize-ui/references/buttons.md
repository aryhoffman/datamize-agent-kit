# Buttons

Status: decided 2026-12-14, extended 2026-12-15/16, 2026-12-31. Applies to every app. Hover, pressed, focus and disabled looks are in `states.md`; where a form's buttons go and when Submit is enabled are in `controls/forms.md`.

## Contents

- Always use the app's Button component
- Size
- Variants
- Dark surfaces (dark brand cards, hero bands)
- Icon buttons
- Loading
- Button order in footers
- Confirm before delete
- Checklist

## Always use the app's Button component

- Every button is the app's one shared Button component, never a raw button element outside the UI-components folder. A link that looks like a button renders through the same component.
- Never restyle a Button for colour, height, padding, radius or font size. If a look is missing, it is a missing variant: raise it, don't invent it. Layout-only adjustments are fine (full width, flex grow, alignment, margin).

### Exception: structural controls

Clickable parts of other components are not Buttons and keep a plain button element: list and thread rows, search-result rows, grid and calendar cells, day tiles, preset pills, sortable table headers, calendar event chips, and the "×" inside a chip. Their look comes from their own rule (`controls/select.md`, `controls/data-table.md`, `lists.md`). They must:
- be a real `button` element with `type="button"`, never a clickable `div`;
- have a visible focus ring and the hover, pressed and disabled states from `states.md`;
- not look like a Button (no Button border, fill or height).

Navigation items (sidebar rows) and whole-row links in lists are not buttons either.

The chip "×" has an `aria-label` ("Remove Morning") and no tooltip.

## Size

One height everywhere, same as inputs in `forms.md`:

| Size | Mouse | Touch (coarse pointer) | Use |
|---|---|---|---|
| `default` | 36px high, 12px side padding | 44px high | every text button |
| `icon` | 36 × 36px | 44 × 44px | icon-only buttons |

- Height is decided by pointer type (the `pointer: coarse` media query), not screen width or page type.
- No small, large or extra-small sizes and no per-button heights. If a button looks wrong at 36px, the layout around it is wrong; fix the layout. A button that needs to stand out uses a stronger variant, not a bigger size.
- A full-width button (a "Continue" under a form) is the same height, only wider.
- A link styled as a button uses the same styles and height.
- This matches inputs, filter pills and pickers, so a row of mixed controls lines up.
- The theme's standard control radius, text 14px medium, icon 16px, 6px between icon and text.

## Variants

Only these exist. Remove any other variant (`success`, `label`, `icon`, etc.) and convert its uses.

| Variant | Look | Use |
|---|---|---|
| `default` | solid primary | the main action of a card, dialog or form step |
| `cta` | brand accent (theme token `--cta`) | the one main action of a page or card ("Add room", "New event", "Book a visit", "Check in") and the final submit of a public or multi-step flow (`forms.md`). At most one per view. Same weight as other buttons, never bold. Approve, Continue and other primary actions use `default` |
| `secondary` | tinted | a second action of equal standing next to `default` |
| `outline` | border, background fill | Cancel, Back, toolbar buttons, filter triggers; any card- or background-coloured button |
| `ghost` | no border, no fill until hover | low-weight actions inside rows, cards, menus; icon buttons in toolbars |
| `destructive` | see below | deleting or removing |
| `link` | text with underline on hover | inline actions inside text |

An app with no brand accent maps `--cta` to `--primary` in its theme file. Every filled variant takes its text colour from its own `-foreground` token (`--cta-foreground`, `--destructive-foreground`), never from another variant's colour such as `primary`. That keeps it readable inside `.surface-inverse`.

### `link` sits inside text

- `link` has no height or padding, and its font size is inherited from the sentence around it. It reads as part of the sentence ("Didn't get it? Send again").
- A standalone low-weight action with nothing around it (a "See all" under a card, "Change something" on its own line) is `ghost`, not `link`, so it keeps the 36/44px hit area.

## Dark surfaces (dark brand cards, hero bands)

- No "on dark" variants. A dark surface is a theme scope: wrap it in a class (`.surface-inverse`) defined in the theme file. That class remaps `--primary`, `--foreground`, `--accent`, `--border` and `--ring` to colours that work on that background.
- It remaps `--destructive` / `--destructive-foreground` and `--cta` / `--cta-foreground` too, so red and brand buttons stay readable.
- Every variant then works unchanged inside it. No colour classes on the buttons themselves.
- Each app defines its own `.surface-inverse` values in its theme file; contrast must pass 4.5:1 for text and 3:1 for the focus ring.

### Destructive has two looks

- **Final confirm** (the Delete button inside a confirmation dialog): solid `destructive` fill with `destructive-foreground` text.
- **Inline trigger** (a Delete or Remove button on a page, row or card that opens the confirm or removes something undoable): pale, `destructive` at 10% with `destructive` text; 20% on hover.

Implement as two variants: `destructive` (solid) and `destructive-soft` (pale). Never use the solid one outside a confirmation dialog. Both use the standard focus ring (`states.md`); no red ring.

## Icon buttons

- The `icon` size, usually the `ghost` variant; `outline` when it stands alone in a toolbar.
- Always an `aria-label` that names the action ("Delete note", not "Delete" or "Trash").
- Always a tooltip showing the same text on hover and focus.
- A button that is icon-only in one state (a collapsed sidebar) renders a separate `icon`-size button with a tooltip in that state. Never resize a text button with overrides.
- Text buttons with an icon: icon before the text, except "Next" / forward arrows and dropdown chevrons, which go after.

## Loading

While the action runs:

1. The button is `disabled`.
2. The app's spinner icon (16px, spinning) replaces the leading icon or is added before the text.
3. The label changes to the "-ing" form with an ellipsis character: "Save" → "Saving…", "Delete" → "Deleting…", "Send" → "Sending…".
4. The button keeps its width (a minimum width equal to its idle width) so the layout doesn't jump.
5. Other buttons in the same footer (Cancel) are disabled too.

One spinner per app, from the app's icon set. Every loading state uses it.

## Button order in footers

- Right-aligned row, 8px apart.
- Cancel / Back on the left (`outline`), the action on the right (`default`, `cta` or `destructive`).
- Never a `ghost` Cancel next to a filled action; always `outline`.
- The cancel button's label says what staying means when "Cancel" would be ambiguous: in a "Cancel visit?" dialog it is "Keep it", not "Cancel". Otherwise "Cancel".
- Three buttons (a `destructive-soft` trigger, Cancel, Save): the trigger goes on the far left (from the `sm` breakpoint up); Cancel and Save stay on the right. On phones the trigger is at the bottom of the stack.
- In dialogs on phones, stack full width with the action on top.
- Submit enabled only when the form is valid (rule in `forms.md`).
- A hint explaining why Submit is disabled ("Pick a room to save.") sits directly above the button row, aligned with the buttons (right on desktop), never on the opposite side.

## Confirm before delete

- **Permanent delete** (cannot be restored): always a confirmation dialog (an alert dialog, which needs an explicit choice).
  - Title names the thing: "Delete note “Intake call”?"
  - Body says what is lost and that it can't be undone.
  - Buttons: `outline` "Cancel" (gets focus first), solid `destructive` "Delete" — the verb, never "OK" or "Yes".
- **How to tell:** an action is restorable only if the database can fully undo it and nobody was notified (no email, message or push). Otherwise it is permanent. Reject, decline, close and remove-role follow this test case by case.
- **Restorable delete** (archive, deactivate, soft delete, remove from a list, remove a role): no dialog. Do it at once and show a toast with an "Undo" action for about 5 seconds.
- **Recorded decisions about a person** — approving or declining an application, and similar consequential status calls that go on file as a judgment — are the exception to the restorable rule above: always open a confirm dialog even though Undo follows, because a stray click records a decision about a real person. Title is the question ("Decline Dana’s application?"); secondary is `outline` "Cancel"; primary is the verb — `destructive` for "Decline"/"Reject", `default` for "Approve" — never "Yes", "No" or "OK". Still show the "Undo" toast on success.
- Bulk deletes are always confirmed and the title states the count: "Delete 12 records?".

## Checklist

- [ ] No raw button element outside the UI-components folder
- [ ] Only the variants and sizes above
- [ ] Every icon button has `aria-label` + tooltip
- [ ] Every async button disables, spins, says "…ing" and keeps its width
- [ ] Footers: Cancel left (outline), action right
- [ ] Permanent delete confirmed; restorable delete has Undo
- [ ] Recorded person-decisions (approve/decline) confirm with a verb + "Cancel", even with Undo
