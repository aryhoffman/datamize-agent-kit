# Reviewing a screen (UI/UX review)

Status: decided (2026-12-21) (2026-12-17). Use this when the user asks "review this screen", when finishing UI work, and before a PR that changes screens. It is the repeatable form of the Misameach `/today` review (2026-12-14).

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

5. **Measure, don't guess**: contrast of every text/background pair that looks pale, tap-target sizes, gaps between sections and rows, and whether any text wraps or is cut that should not be.
6. **Look at the whole screen as a user**: what is the one thing to do here, and is it clear in 3 seconds? Is the main action obvious (one `cta` at most)? Is anything there that the user doesn't need? Is the same thing shown in two different ways?
7. **Report**.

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
- A section bare on the page where others are cards.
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
