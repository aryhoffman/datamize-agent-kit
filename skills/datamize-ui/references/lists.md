# Lists and sections on a page

Status: decided 2026-12-14. For lists of things that are not a data table (those follow `controls/data-table.md`): "Today", waiting lists, uncovered shifts, activity feeds.

## Sections

- Every section is a card. No section sits bare on the page.
- A card has rounded corners and a visible border that matches the other cards in the app. When a shared card constant or class exists, use it; don't write a new one.
- A card holds a section label (see `tokens.md`) and its rows. Cards are 32px apart.
- A "see all" link goes at the bottom of the card: `Go to <place> · <n> more`.

## Page header

- A search input sits right-aligned in the page heading row, not inside a card. Filters go below it.

## Row

Every list row has up to four parts, top to bottom:
1. **Primary line**, semibold: the name or title, followed by the type label when types are mixed (see Row type label), followed by a **status badge** when the record has a status. The badge uses the Badge component (rounded, tinted — see Links and badges), never plain text. When there is a time, it goes at the start: `Thu 4:00 PM · Team meeting`.
2. **Description line**, optional, regular weight: a note, reason or summary when the record has one. Omit it when there is nothing to show — don't leave an empty line.
3. **Date line**, muted: when the record was created or last changed (`applied Nov 26, 2018`). Keep it on its own line — don't concatenate it with the type label.
4. **Badge**, optional, right-aligned and vertically centred on the row — for a category or attention indicator that is separate from the status on the primary line.

- Do not put the time in its own column; it makes narrow screens wrap.
- Times never wrap (no line break inside a time), and write ranges as `6:00–6:45 PM`.
- The whole row is the link when it opens something; no separate "View" link.
- **One button** in a row goes at the right, where the badge goes. **Two or more** go under the row's text, starting at the same left edge, 12px below it and 8px apart, on desktop and phone alike. Never leave a wide gap between a record and the buttons that act on it. Then the row's title is the link, not the whole row.
- Every row in a list has the same buttons in the same order: main action (`default`), others (`outline`), then the destructive one. Set a minimum width on row action buttons so they align across rows — a narrow "Close" next to a wide "Decline" looks ragged.
- Never cut off the text that identifies the row. The title and the secondary line wrap to a second line; only the time and the badge stay on one line. Cut with `…` only after two lines. In a narrow column, widen the column before cutting text.
- **Mobile squeeze:** when a row has text and buttons or badges sharing the same line, the text must not be squeezed or broken mid-word by the sibling elements. At narrow widths, buttons wrap below the text rather than compressing it. Use `break-words` (or `overflow-wrap: break-word`) only on the text element itself, never on a container that also holds a badge or button — that breaks the word at the badge boundary instead of wrapping naturally.
- **Row dividers:** every list card has a visible divider (1px `border`) between rows. All list pages use dividers — not just some.
- **Hover on list rows:** every list row that opens something has a hover state matching `states.md` (lighter brand tint, `accent` at 60%), the same as data-table rows. A list page must not feel dead compared to a table page.
- **Search on long lists:** a list page with more than roughly 10 rows gets a search input, right-aligned in the page heading row (same as data tables). Without it, users scroll the full list to find a name.

## Pagination

- **Pagination sits outside the card**, below it, consistent with data tables. Never inside the card with the rows.
- **Options:** 10, 25, 50 and 100 rows per page, default 10. Every paginated page in the app uses this exact set — no page picks its own options. No search on the chooser — there are only four choices.
- **Page change scrolls to top** of the list (the page heading row), so the user starts reading the new page from the top.

## Focus after a list action

- After an action removes or changes a row (approve, delete, archive), move focus to the next row in the list, or to the previous row if the last row was removed. Never let focus reset to the top of the page.

## Row type label

- When a list mixes more than one kind of item (families and volunteers, shifts and meetings), the type label sits on the primary line after the name: `Malka Berliner  Volunteer  New`. It is regular weight, muted, visually distinct from the semibold name. Without the label, the user cannot tell what a row is at a glance.

## Dates

- Relative ("3 days ago") up to 30 days; after that the date ("Nov 12"), with the year when it isn't this year ("Oct 13, 2024"). One helper for the whole app; no page keeps its own.

## Links and badges

- Links underline on hover and keyboard focus (see `states.md`). A link inside running text may stay underlined.
- Badges: neutral for information, amber for "needs attention". Text on a badge keeps 4.5:1 against its own tint.
- A badge grows with its text, never a fixed height. One too long to sit at the right takes its own line.

## Side columns

- A side column that holds list cards is at least 24rem wide. A narrower column makes rows wrap on every line.
- If a row still wraps at that width, let it wrap (see Row). Don't shorten wording to make it fit.
