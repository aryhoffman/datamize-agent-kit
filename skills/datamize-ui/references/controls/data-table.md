# Data tables

Status: decided 2026-12-14.

## Toolbar
- Search box, filter pills, settings pills and the active-filter chip row follow `select.md`.
- Row count under the toolbar, with the table's own noun (singular and plural):
  - all rows fit on one page: `4 orders` (`1 order`);
  - more than one page: `1–25 of 180 orders`;
  - when filters narrow the list, add `(240 in all)`.
  - The noun is whatever the page shows ("orders", "invoices", "members"), not a generic word.
- **Narrow screens:** when filter pills do not fit one line, they wrap onto a second line. Every filter must stay in the visible viewport — no sideways scrolling that hides filters.
- **Alignment:** the toolbar's left edge aligns with the page heading and the table content. No extra indent or offset that makes the filters drift from the heading above or the data below.

## Moving through rows
- **Pages**, always: `Previous` / `Page 2 of 8` / `Next`, and a "Rows per page" setting pill (10, 25, 50, 100), default 10. Every paginated page in the app uses this exact set — no page picks its own options.
- **Page change scrolls to top** of the table (the toolbar row), so the user reads the new page from the top.
- No infinite scroll or "load more", unless the product owner approves it for a specific table.
- If infinite scroll is approved for a table, it must also have: the count always visible (`Showing 100 of 14,680`), the loaded rows and scroll position kept when the user comes back from an item's page, and a `Back to top` button after scrolling.

## Header
- 14px sentence-case semibold labels. Not uppercase — table headers are not section labels.
- **Background:** the header row must be visibly darker than both the card surface and the zebra stripes, so it clearly separates from the data rows (e.g. `muted` in light mode, a darker surface shade in dark mode). Every header cell, including the select-all checkbox cell, sits on the same background. No two-tone header row.
- **Sticky:** the entire toolbar area (row count, filters, settings pills) AND the header row stick to the top while the data rows scroll. The header background must be opaque so rows do not show through.
- **Hover:** hovering a header cell tints only that cell (`muted` at 50%), never the entire header row. The hover must cover the full cell area, not just the text.
- Sortable columns: the header is a button with a pointer cursor. The sorted column shows ↑ or ↓ in the primary colour. Unsorted columns show no arrow — the pointer cursor is enough to signal they are sortable. Set `aria-sort` on sortable headers. Non-sortable columns are not buttons and have a default cursor.
- One click sorts ascending, a second click descending.

## Rows
- **Row height:** cells use 8px horizontal and 12px vertical padding, giving roughly 40–44px rows — compact enough for scanning, tall enough to click comfortably. Header cells are 40px high.
- **Zebra stripes:** `muted` at 30% on every second row. The hover tint must be stronger than the stripe so it is visible on both striped and plain rows.
- The whole row opens the item's page; the first cell is also a real link (for keyboard and "open in new tab").
- Hover: lighter brand tint (`states.md`).
- **Column alignment:**
  - Text, names, labels: left-aligned.
  - Numbers, money, ratings, counts: right-aligned, in tabular figures. Money includes a currency symbol (`$1,234.56`).
  - Dates: left-aligned (they read as text, not as digits to compare).
  - Badges and status chips: left-aligned.
  - Checkboxes: centred.
  - Header labels are always left-aligned, even over right-aligned number columns.
- A missing value shows `—` (an em dash), never a blank, on tables and on cards, so values stay in the same place from row to row.

## Empty table
- Nothing in the table at all: `Nothing to display.`
- Search or filters leave nothing: `Nothing matches. Clear the search or filters.`

## On a phone
Below the `md` breakpoint the table becomes a list of cards, one per row: the row's name as a link on top, then label–value lines. Filters, paging and the row count stay the same.
- **Which values:** the columns the table shows at its narrowest table width (the ones never hidden on smaller screens), in the table's order. Nobody picks card values by hand; to change them, change which columns hide.
- **Sorting:** a `Sort: <column> ↑/↓` setting pill in the toolbar (phones only), listing the sortable columns; picking the current column again flips the direction. It lists every sortable column, including ones the cards do not show; the pill label names the active column.

## Optional features
Add these only when a table needs them. When present, they work like this:
- **Column picker**: a toolbar button opening a list of columns grouped by source, with search; the choice is remembered per browser.
- **Row selection and bulk actions**: a checkbox column (header checkbox selects the page), and an `Actions` menu in the toolbar that lists what can be done with the selected rows (e.g. tag, compare, export CSV). Without bulk actions, there are no row checkboxes. On phones, when bulk actions exist, each card has its own checkbox at the top-left (44px tap area) so a few cards can be picked; a selected card gets a `primary` border at 50% and a `primary` 5% tint; the toolbar shows `3 selected`. (Checkboxes here select table rows; lists in dropdowns use tick marks, see `select.md`.)
