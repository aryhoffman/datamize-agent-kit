# Buttons

Status: decided 2026-12-14, extended 2026-12-15/16. Applies to every app. Reference component: `src/components/ui/button.tsx` (shadcn). Hover, pressed, focus and disabled looks are in `states.md`; where a form's buttons go and when Submit is enabled are in `controls/forms.md`.

## Always use the Button component

- Never a raw `<button>` outside `components/ui/`. Wrap anything clickable that looks like a button in `Button` (use `asChild` / `render` for links).
- Never restyle a Button with ad-hoc classes for colour, height, padding, radius or font size. If a look is missing, it is a missing variant: raise it, don't invent it. Layout-only classes are fine (`w-full`, `flex-1`, `w-fit`, `self-start`, `mr-auto`).

### Exception: structural controls

Clickable parts of other components are not Buttons and keep a raw `<button>`: list and thread rows, search-result rows, grid and calendar cells, day tiles, preset pills, sortable table headers, calendar event chips, and the "×" inside a chip. Their look comes from their own rule (`controls/select.md`, `controls/data-table.md`, `lists.md`). They must:
- be a real `<button type="button">`, never a clickable `div`;
- have a visible focus ring and the hover, pressed and disabled states from `states.md`;
- not look like a Button (no Button border, fill or height).

Navigation items (sidebar rows) and whole-row links in lists are not buttons either.

The chip "×" has an `aria-label` ("Remove Morning") and no tooltip.

## Size

One height everywhere, same as inputs in `forms.md`:

| Size | Mouse | Touch (`pointer-coarse:`) | Use |
|---|---|---|---|
| `default` | `h-9` (36px), `px-3` | `h-11` (44px) | every text button |
| `icon` | `size-9` | `size-11` | icon-only buttons |

- Height is decided by pointer type (`pointer-coarse:`), not screen width or page type.
- No `sm`, `lg` or `xs` sizes and no per-button height classes (`h-7`, `h-11`, `h-12`, `min-h-11`). If a button looks wrong at 36px, the layout around it is wrong; fix the layout. A button that needs to stand out uses a stronger variant, not a bigger size.
- A full-width button (a "Continue" under a form) is the same height, only wider.
- A link styled as a button (`Link` with `buttonVariants`) uses the same styles and height.
- This matches inputs, filter pills and pickers, so a row of mixed controls lines up.
- Radius `rounded-lg`, text `text-sm font-medium`, icon `size-4`, gap between icon and text `gap-1.5`.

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

An app with no brand accent maps `--cta` to `--primary` in its theme file. Every filled variant takes its text colour from its own `-foreground` token (`--cta-foreground`, `--destructive-foreground`), never from another variant's colour such as `text-primary`. That keeps it readable inside `.surface-inverse`.

### `link` sits inside text

- `link` has no height or padding (`h-auto p-0`), and its font size is inherited from the sentence around it. It reads as part of the sentence ("Didn't get it? Send again").
- A standalone low-weight action with nothing around it (a "See all" under a card, "Change something" on its own line) is `ghost`, not `link`, so it keeps the 36/44px hit area.

## Dark surfaces (navy cards, hero bands)

- No "on dark" variants. A dark surface is a theme scope: wrap it in a class (`.surface-inverse`) defined in the theme file. That class remaps `--primary`, `--foreground`, `--accent`, `--border` and `--ring` to colours that work on that background.
- It remaps `--destructive` / `--destructive-foreground` and `--cta` / `--cta-foreground` too, so red and brand buttons stay readable.
- Every variant then works unchanged inside it. No colour classes on the buttons themselves.
- Each app defines its own `.surface-inverse` values in its theme file; contrast must pass 4.5:1 for text and 3:1 for the focus ring.

### Destructive has two looks

- **Final confirm** (the Delete button inside a confirmation dialog): solid `bg-destructive text-destructive-foreground`.
- **Inline trigger** (a Delete or Remove button on a page, row or card that opens the confirm or removes something undoable): pale, `bg-destructive/10 text-destructive hover:bg-destructive/20`.

Implement as two variants: `destructive` (solid) and `destructive-soft` (pale). Never use the solid one outside a confirmation dialog. Both use the standard focus ring (`ring-ring`, `states.md`); no red ring.

## Icon buttons

- `size="icon"`, usually `variant="ghost"`; `outline` when it stands alone in a toolbar.
- Always an `aria-label` that names the action ("Delete note", not "Delete" or "Trash").
- Always a `Tooltip` showing the same text on hover and focus.
- A button that is icon-only in one state (a collapsed sidebar) renders a separate `size="icon"` button with a tooltip in that state. Never resize a text button with overrides.
- Text buttons with an icon: icon before the text, except "Next" / forward arrows and dropdown chevrons, which go after.

## Loading

While the action runs:

1. The button is `disabled`.
2. A spinner (`Loader2` with `animate-spin`, `size-4`) replaces the leading icon or is added before the text.
3. The label changes to the "-ing" form with an ellipsis character: "Save" → "Saving…", "Delete" → "Deleting…", "Send" → "Sending…".
4. The button keeps its width (set `min-w` to the idle width or reserve it) so the layout doesn't jump.
5. Other buttons in the same footer (Cancel) are disabled too.

One loading component per app: use `Loader2` from lucide. Remove app-specific `Spinner` wrappers or make them render `Loader2`.

## Button order in footers

- Right-aligned row, `gap-2`.
- Cancel / Back on the left (`outline`), the action on the right (`default`, `cta` or `destructive`).
- Never a `ghost` Cancel next to a filled action; always `outline`.
- The cancel button's label says what staying means when "Cancel" would be ambiguous: in a "Cancel visit?" dialog it is "Keep it", not "Cancel". Otherwise "Cancel".
- Three buttons (a `destructive-soft` trigger, Cancel, Save): the trigger goes on the far left with `sm:mr-auto`; Cancel and Save stay on the right. On phones the trigger is at the bottom of the stack.
- In dialogs on phones, stack full width with the action on top (`flex-col-reverse sm:flex-row`).
- Submit enabled only when the form is valid (rule in `forms.md`).
- A hint explaining why Submit is disabled ("Pick a room to save.") sits directly above the button row, aligned with the buttons (right on desktop), never on the opposite side.

## Confirm before delete

- **Permanent delete** (cannot be restored): always a confirmation dialog (`AlertDialog`).
  - Title names the thing: "Delete note “Intake call”?"
  - Body says what is lost and that it can't be undone.
  - Buttons: `outline` "Cancel" (gets focus first), solid `destructive` "Delete" — the verb, never "OK" or "Yes".
- **How to tell:** an action is restorable only if the database can fully undo it and nobody was notified (no email, message or push). Otherwise it is permanent. Reject, decline, close and remove-role follow this test case by case.
- **Restorable delete** (archive, deactivate, soft delete, remove from a list, remove a role): no dialog. Do it at once and show a toast with an "Undo" action for about 5 seconds.
- Bulk deletes are always confirmed and the title states the count: "Delete 12 families?".

## Checklist

- [ ] No raw `<button>` outside `components/ui/`
- [ ] Only the variants and sizes above
- [ ] Every icon button has `aria-label` + tooltip
- [ ] Every async button disables, spins, says "…ing" and keeps its width
- [ ] Footers: Cancel left (outline), action right
- [ ] Permanent delete confirmed; restorable delete has Undo

## Catch-up (Tru-Optic)

Its default is 40px and its small size 36px, with a few hand-set 28px and 32px buttons, a solid-only `destructive`, a one-off `success` variant and 44 files with raw `<button>`. Move to this rule when Tru-Optic is next touched; Misameach was converted on branch `ui/buttons-rule` (2026-12-16).
