Changes to the datamize-ui skill.

## 2027-01-02

- Overlays: unsaved input in a form overlay (dialog or sheet) is confirmed before it is lost — backdrop-click and `Escape` show "What you entered has not been saved." with **Keep editing** / destructive **Discard**; X, Cancel and a successful save close directly.
- Overlays: an `AlertDialog` that holds an editable field counts as a form overlay and follows the unsaved-input rule (a plain no-input confirm may still close on the backdrop).
- Overlays: the corner Close X is always shown, even when the body or footer already has a Close/Cancel button — on a phone the X is the expected way out.
- Overlays (tailwind-shadcn): replace stock shadcn's `bg-black/10` + blur backdrop with `bg-black/50`, no blur; implement the discard guard once on the shared `Dialog`/`Sheet` wrapper via a `dirty` boolean + `onDiscard`, not per form.
- Forms: new "Create and edit forms match" — an entity's create and edit forms must enforce the same required fields and save-gating; a gate present on one and missing on the other is a bug (the edit form looks fine while accepting input create rejects). Prefer a shared form/validation so rules can't drift.
- Review step 5: when a screen edits an entity another screen creates, diff their validation by reading both — this class is invisible on screen. (Companion rule added to `datamize-app-architecture` rule 8.)

## 2027-01-01

- Forms (Errors): the submit button stays enabled when the form is invalid (disabled only while saving). A submit attempt — click or Enter — reveals every error at once and moves focus to the first invalid control, not the summary. Replaces the old "disable the button until the form is valid" rule (a disabled submit is an anti-pattern: the one obvious action explains nothing).
- Forms (Errors): groups with no single input (chip/radio groups, checkbox sets, a time grid or day-tile picker) show the same border + ring + reserved message line, count as touched on a submit attempt, and link to their message with `aria-describedby`. The ring around a group must take no layout space, so revealing it never moves the chips.
- Forms (Errors): a control taller than the viewport (e.g. a long exact-times grid) puts its error message above the control, so focusing its first cell doesn't scroll the message off screen.

## 2026-12-31

- Forms (Errors): reserve the error line below each field whether or not an error shows, so revealing a blur message never shifts the fields below (a mid-click layout shift was swallowing the first click on a chip). Two lines reserved on phone. Border and message must always agree, driven by one value.
- Overlays: a confirm/action dialog stays open when its action fails (error shown inline, `role="alert"`), and closes only on success — never close-and-toast. Keeps typed input and lets the person retry.
- Buttons: recorded decisions about a person (approve/decline an application) always confirm, even though restorable with Undo — an explicit exception to the restorable-no-dialog rule. Confirm uses a question title, `outline` "Cancel", and a verb primary (`destructive` decline / `default` approve); never Yes/No/OK.

## 2026-12-28

- Contents lists added to the reference files over 100 lines (buttons, date and time, forms, select, Tailwind/shadcn).

## 2026-12-25

- Lists: a card has a visible border matching the rest of the app; use the existing constant.
- Review step 5: compare with all screens that use the same section kind, not just two.
- Lists: a badge grows with its text, never a fixed height.
- Tokens: on a tinted surface, use that surface's `-foreground` token for muted text.
- Accessibility: third-party widget markup is yours — run axe, check keyboard.
- Accessibility: a page with no visible title gets a screen-reader-only h1.
- Builder: reinforced "every section is a card" — search and reuse the existing card constant before building.
- Lists: search input right-aligned in the page heading row, not inside a card; filters below.
- Review step 5: check search input placement in the comparison list.

## 2026-12-24

- `lists.md` › Row: where a row's buttons go. One at the right; two or more under the text.
- `review.md`: compare a screen with the two nearest to it in kind.
- `content.md` › Voice: show a saved name exactly as it is, with no word added.
- `controls/select.md`: one dropdown style everywhere (the list picker with search). The simple select and the on/off filter pill are removed; Yes/No filters and view settings use the list picker.
- `controls/select.md`: settings (rows per page, sort, match, "Color by") apply as soon as you pick, with no Apply button. Filters keep Apply.
- `scripts/audit-ui.sh`: `--since=<ref>` checks only the lines a branch adds. Preflight runs it that way.
- `scripts/a11y-audit.spec.ts`: the docs now say to copy it into the app; it can't run from the kit's folder.
- `scripts/a11y-audit.spec.ts`: accepts a skip link to any target, not only `#main` or `#content`.
- Docs no longer mention a `PreCommit` hook: Claude Code has no such event, so it never ran and was removed earlier.
- `overlays.md`, `stacks/tailwind-shadcn.md`: only the dialog body scrolls, and the scrollbar never covers content.

## 2026-12-23

- Rules are stack-neutral: every rule is a design value (px, theme token names, behaviour). No framework, styling system or component library is assumed.
- `references/stacks/tailwind-shadcn.md` (new): how to write each rule with Tailwind CSS and shadcn/ui (Radix or Base UI). Another stack gets its own file.
- `SKILL.md`: read the app's stack first and the matching `stacks/` file; `audit-ui.sh` is for Tailwind + JSX apps only.

## v1.0 — 2026-12-21

Initial release.

### Enforcement

- `scripts/audit-ui.sh`: static checks for hardcoded colours, arbitrary px values, raw form elements and missing labels.
- `scripts/a11y-audit.spec.ts`: Playwright and axe-core WCAG 2.2 AA scan at 1280px and 390px.

### References

- Added `foundations.md`, `layout.md`, `feedback.md`, `overlays.md`, `accessibility.md`, `content.md` and `review.md` (all default status).
- Added `controls/date-time.md` for date and time pickers.
- Added `README.md` for onboarding: registration, invocation, scripts and file map.

### Forms

- Validate inline, and disable Save until the form is valid, with no tooltip on the disabled button.
- Validate on blur, with a stronger rule for when errors appear.
- Added a form audit checklist.
- The required-fields note takes `mt-5` spacing and is right-aligned.

### Tokens

- Added notes that dark mode is off unless the app has it.
- Added category colours and tap target sizes.

### Already decided before this branch

- `controls/select.md`, `controls/data-table.md` and `controls/forms.md`.
- `states.md`, `buttons.md` (now complete), `lists.md` and `tokens.md`.
