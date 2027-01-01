# Reviewing a screen (UI/UX review)

Status: decided (2026-12-21). Use this when the user asks "review this screen", when finishing UI work, and before a PR that changes screens.

## Steps

1. **Open the screen** at 1280px and 390px (and 768px if it has a tablet layout), with real or seed data. If you can't open it, say so; don't review from code alone.
2. **Walk the states**: loading, empty (first use and no results), error, one item, many items, long text, missing values.
3. **Keyboard**: Tab through the screen; check focus is visible and the order is right; open and close every overlay.
4. **Check against the rules**, in this order, reading only the files that apply:

| Area | File |
|---|---|
| Frame, header, width, page states | `layout.md` |
| Type, spacing, colour roles, radius, icons | `tokens.md`, `foundations.md` |
| Buttons, controls, forms, tables, lists | `buttons.md`, `controls/*`, `lists.md` |
| Hover, pressed, focus, disabled | `states.md` |
| Loading, empty, error, toasts | `feedback.md` |
| Dialogs, sheets, popovers | `overlays.md` |
| Wording and formats | `content.md` |
| Accessibility | `accessibility.md` |

5. **Compare it with its neighbours.** Search the app for every screen that uses the same kind of section (cards, lists, panels). If more than two exist, check all of them — not just the two nearest. Look at the screenshots side by side: card borders and shadows, section labels, content width, row layout, where buttons sit, search input placement (right-aligned in the heading row, not inside a card), spacing. A border, shadow or ring that differs from the rest is a finding. The same kind of content must look the same on each. A difference with no recorded reason in `docs/DESIGN_DECISIONS.md` is a finding, even when each screen looks fine alone. Say which screen follows the rules. **When a screen edits an entity that another screen creates, also diff their validation** — read both forms and compare their required fields and save-gating. A field that blocks Save on create but not on edit (or the reverse) is a finding; this one is invisible on screen, so you catch it by reading both, not by looking (`controls/forms.md`, "Create and edit forms match").
6. **Measure, don't guess**: contrast of every text/background pair that looks pale, tap-target sizes, gaps between sections and rows, and whether any text wraps or is cut that should not be.
7. **Look at the whole screen as a user**: what is the one thing to do here, and is it clear in 3 seconds? Is the main action obvious (one `cta` at most)? Is anything there that the user doesn't need? Is the same thing shown in two different ways?
8. **Report**.

## Report format

Keep it short. Group by severity, and give each finding the rule behind it.

```
Screen: <name>, checked at 1280 / 390, states seen: <list>, states not seen: <list>

Must fix (breaks a decided rule, accessibility failure, or blocks a task)
1. <what is wrong, where> — rule: <file › section> — fix: <what to change>

Should fix (inconsistent with a default)
2. …

No rule yet (a decision is needed)
3. <what you saw> — options: A / B — recommendation: <one> — would go in: <file › section>

Measured and fine
- <e.g. muted text 4.93:1>
```

- "Must fix" and "Should fix" cite a rule. If you can't cite one, the finding is "No rule yet".
- Don't fix "No rule yet" items by inventing; ask (see `SKILL.md`).
- Say plainly what you did not check.

## Common findings to look for

- Two styles for the same job (section labels, row layouts, badges, empty text).
- A section bare on the page where others are cards (`lists.md`: every section is a card).
- Buttons far from the record they act on, or in a different place from other lists.
- Too many weights or sizes; one-off pixel values.
- Time or name wrapping or cut when it identifies the row.
- Layout shift when data loads; no skeleton; blank area while loading.
- Dead end: an empty or error state with no next action.
- Hover-only information; icon-only button with no label; focus hidden by a sticky bar.
- Colour-only status; muted text lighter than the token; contrast on tinted badges.
- Button used as link or link used as button; two `cta` on one view.
- Form: placeholder as label, error shown only as colour, error cleared on submit, submit disabled with no reason given.
- Phone: horizontal scroll, controls under 44px, keyboard covering the field.
- Wording: "Submit" / "OK", different words for the same thing, ambiguous dates.
- Table header background differs between pages — compare every page that has a data table (`data-table.md` › Header).
- Row hover missing or inconsistent between list pages and table pages — both must follow `states.md`.
- Text squeezed or broken mid-word by buttons or badges at 390px (`lists.md` › Row). Also check at desktop width when a badge or button shares the line — `break-word` on the wrong container breaks the name at the badge edge.
- Page change on a list or table doesn't scroll to the top — the user lands mid-page (`lists.md` › Pagination, `data-table.md`).
- Focus lost after approving, deleting or archiving a row — resets to page top instead of the next row (`lists.md` › Focus after a list action).
- Mixed-type list (families and volunteers, shifts and meetings) where some rows lack a type label on the primary line (`lists.md` › Row type label).
- Status shown as plain text instead of a Badge component (`lists.md` › Row).
- Description or note available on the record but not shown in the row (`lists.md` › Row).
- Date concatenated with the type label on one line instead of its own line (`lists.md` › Row).
- List pagination options don't match the standard set, or a chooser has a search box over fewer than 5 choices (`lists.md` › Pagination).
- Inconsistent wording for the same role or concept across the same page or between pages (`content.md` › Voice).
- Sidebar badge count not updated after a mutation on the current page — stays stale until route change (`navigation.md` › Badges and counts).
- Undo action fails silently with no error toast (`feedback.md` › Toasts).
