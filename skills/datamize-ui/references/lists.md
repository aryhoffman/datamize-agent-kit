# Lists and sections on a page

Status: decided 2026-12-14. For lists of things that are not a data table (those follow `controls/data-table.md`): "Today", waiting lists, uncovered shifts, activity feeds.

## Sections

- Every section is a card. No section sits bare on the page.
- A card holds a section label (see `tokens.md`) and its rows. Cards are 32px apart.
- A "see all" link goes at the bottom of the card: `Go to <place> · <n> more`.

## Row

Every list row has the same three parts:
1. **Primary line**, semibold: the name or title. When there is a time, it goes at the start of this line: `Thu 4:00 PM · Family swim`.
2. **Secondary line**, muted: where, what kind, or since when.
3. **Badge**, optional, right-aligned and vertically centred on the row.

- Do not put the time in its own column; it makes narrow screens wrap.
- Times never wrap: `whitespace-nowrap`, and write ranges as `6:00–6:45 PM`.
- The whole row is the link when it opens something; no separate "View" link.
- Never cut off the text that identifies the row. The title and the secondary line wrap to a second line; only the time and the badge stay on one line. Cut with `…` only after two lines. In a narrow column, widen the column before cutting text.

## Dates

- Relative ("3 days ago") up to 30 days; after that the date ("Nov 12"), with the year when it isn't this year ("Oct 13, 2024"). One helper for the whole app; no page keeps its own.

## Links and badges

- Links underline on hover and keyboard focus (see `states.md`). A link inside running text may stay underlined.
- Badges: neutral for information, amber for "needs attention". Text on a badge keeps 4.5:1 against its own tint.

## Side columns

- A side column that holds list cards is at least 24rem wide (Misameach `/today`). A narrower column makes rows wrap on every line.
- If a row still wraps at that width, let it wrap (see Row). Don't shorten wording to make it fit.
