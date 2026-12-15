# UI rules still to decide (not rules yet)

Source: Misameach `/today` on a phone, reviewed 2026-12-14. Nothing here is decided. Raman decides, then the rule moves into `skills/datamize-ui/references/`.

## What looked wrong or inconsistent

1. **Section labels use two styles.** "LATER TODAY" is small and sits outside a card. "WAITING ON YOU" and "UNCOVERED THIS WEEK" are larger and sit inside cards.
2. **Containers differ.** "Later today" is on the bare page; the other two sections are cards.
3. **Three row layouts for the same job.**
   - Later today: bold time column, bold title, muted place.
   - Waiting: bold name, muted line, badge on the right.
   - Uncovered: bold "Thu 4:00 PM · Family swim", muted place, badge on the right.
4. **Time wraps.** "6:00 PM – 6:45 / PM" breaks onto two lines.
5. **Too many weights.** Bold appears on times, titles and names; headings use another weight again.
6. **Link is underlined at rest.** `states.md` says links underline on hover.
7. **Relative dates run on.** "applied 792 days ago" is unreadable. (The data is seed data, but the format needs a limit.)
8. **Spacing is uneven.** The gap above the first section is much larger than the gap between cards.

## Measured and fine

All muted text is #66708b on white: 4.93:1 (WCAG AA needs 4.5). "New" badge: 4.56:1 on its tint, which only just passes. Amber badge: 5.69:1. Do not make muted text any lighter.

## Proposed rules (to decide)

- **Type scale, five sizes only:** page title, section label, row primary, row secondary, caption. Named tokens, no one-off sizes.
- **Two weights:** regular and semibold. Bold only for the page title.
- **Section label:** one style everywhere: small uppercase, muted, letter-spaced, 12px below it to its content, always outside the card.
- **Sections:** every section is a card, or none is. Pick one.
- **List row:** primary line (semibold), secondary line (muted), optional badge on the right. Times go in the primary line and never wrap (`whitespace-nowrap`, or "6:00–6:45 PM").
- **Spacing scale (4/8 steps):** 32px between sections, 24px card padding, 16px between rows, 12px label to content.
- **Links:** underline on hover and focus only, as in `states.md`; body-text links may stay underlined.
- **Relative dates:** "x days ago" up to 30 days, then the date ("Nov 12").
- **Badges:** one neutral and one amber style are fine; each status colour needs 4.5:1 on its tint.
