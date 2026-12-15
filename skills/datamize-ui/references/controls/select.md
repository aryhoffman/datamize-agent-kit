# Choosing from a list (select, multi-select, picker)

Status: decided 2026-12-11. Dropdowns follow Tru-Optic's style; chips, tiles and radio cards keep Misameach's.
Reference implementation: Tru-Optic `src/components/search/QuickFilters.tsx` (`CheckboxListContent`), `src/components/filters/FilterButton.tsx` and `src/components/tags/TagSelector.tsx`. One change from Tru-Optic: list rows use tick marks, not checkboxes (see §2, List).

## 1. Which control

Terms:
- **Filter**: narrows or changes what a page shows (toolbar, table, calendar). It is not saved as data.
- **Form field**: a value the user saves with a form.

Go down this list; the first match decides.

1. Runs a command (rename, remove, sign out) → **Action menu** (`DropdownMenu`). Never use it to pick values.
2. Chips, tiles or radio cards today → **keep as they are** (section 4).
3. A table or view setting that applies at once (rows per page, how filters combine, "Color sessions by") → **Simple select** (section 2a).
4. A filter, any number of items → **List picker** (section 2). One pick or several: keep what the code does today.
5. A form field with several picks → **List picker**, multi (section 2).
6. A form field with one pick from a fixed list of up to 4 → **Simple select** (section 2a).
7. Any other one-pick form field (5 or more items, or a list that can grow) → **List picker**, single (section 2).
8. Add an existing item to a list, taking effect at once (assign a coordinator) → **Add-to-list picker** (section 3a).
9. Pick an existing item or create a new one, taking effect at once (tags) → **Searchable picker** (section 3).

New screens follow the same list. For 2–4 options on a new screen:
- Public pages (sign-up forms): chips (section 4).
- Staff screens: tiles or radio cards with a caption under each option when the choice needs explaining; otherwise a simple select.

Never use a native `<select>`, or a `DropdownMenu` with checkbox items, to choose values.

## 2. List picker (one or many)

One component for single and multi-select. Everything below applies to both unless noted.

### Trigger
- Toolbar/filter use: pill button with an icon, the label, and a chevron. Every filter pill has an icon, in page toolbars and table filters alike; never mix pills with and without icons in one toolbar.
  - Nothing picked: the label alone ("Room").
  - Something picked: primary tint, plus a count badge (multi) or `Label: value` (single, e.g. "Room: Gym").
  - Open: primary tint with a ring; the chevron points up.
- Form use: a full-width field box with the label above it (`htmlFor`/`id`), as Tru-Optic's form selects do. It opens the same panel. The box shows:
  - nothing picked: the placeholder, muted;
  - one pick: its label;
  - several picks: the first 2 labels in list order, then `+ N more` when there are more (e.g. "Sarah, David + 2 more"). No other summary wording ("Everyone", "6 volunteers").

### Panel
1. **Title** (the field name, e.g. "Owner Name"), **in filter mode only**. In forms the field's label already sits right above the box, so the panel has no title; it is named by that label for screen readers (`aria-labelledby`).
2. **Search box**, always shown and focused on open. Placeholder: `Search <plural noun>...`. 36px tall (44px on touch), with 16px text on touch screens (stops iOS zoom).
3. **Scope toggle** (optional): a segmented control under the search when the list has a natural split, e.g. "Individuals / All Types".
4. **Selected chips** (multi only): under the search, each with a remove button that has `aria-label="Remove <label>"`. Labels over 20 characters are cut with "...".
5. **List**: scroll area showing about 7 rows before it scrolls.
   - Row (one pick and several picks alike): the same as the simple select. A check mark on the left of each picked row, in a fixed left gutter, and the picked row's label in semibold. The accent background marks only the row under the pointer or keyboard (hover, see `../states.md`), never "picked". When the list opens, the keyboard position starts on the first picked row; then the label (truncated), an optional muted note, and an optional count right-aligned in tabular numbers. No checkboxes and no radio circles: every list looks the same. Several picks show as several ticked rows, plus the chips and the "n of N selected" status. Several-pick lists set `aria-multiselectable="true"` so screen readers still say several can be picked.
   - A row may carry a short muted note after the label ("· busy then"). The note informs; it never disables the row.
   - Order: with no search text, keep the order the list is given (a lookup table's `sort_order`, or the app's own order). With search text, matches that start with it come first, then matches that contain it; each group keeps the given order. Callers pass lists already sorted (A–Z when there is no meaningful order).
   - Search finds nothing: `No results`.
   - The list itself is empty (nothing to choose yet): a specific message, e.g. `No approved volunteers yet.`
6. **Footer**:
   - Left: `Clear all` (only when something is picked and the field may be empty), then a status line: `3 of 50 selected`, or for server-limited lists `Top 200 of 47035 — search to narrow`.
   - The `n of N selected` count shows only when several can be picked; one-pick lists never show it (the server-limit line can still show).
   - Right: **Apply** button.
   - Form mode, one pick: no count and no Apply (a count of 1 says nothing). Form mode, several picks: no Apply; the status line stays, and `Clear all` only where empty is allowed.

### Behaviour
- Multi: picking rows changes a draft. **Apply** commits and closes. `Clear all` commits at once. Closing without Apply discards the draft.
- Single: picking a row changes a draft (it gets the check mark). **Apply** commits and closes, the same as multi.
- **In forms there is no Apply button.** Picking sets the field's value, and the form's Save commits it. Single closes on pick; multi stays open until Escape or a click outside.
- **A field that saves on its own** (no form Save button): picking saves at once, after any confirm step the field needs (e.g. "Close this family?"). No Apply.
- **Empty form field:** the trigger shows a muted placeholder (e.g. `Not set (Inquiry)`). The list has no "Not set" or "None" row.
- **`Clear all` only where empty is allowed:** always on filters and optional fields; hidden on required fields that can't be emptied.
- **Nothing picked means no filter: everything shows.** There is no "All …" row in the list. `Clear all` is how you get back to everything, for single and multi.
- Escape or a click outside closes the panel and discards the draft. Search text resets on close.
- Width: at least as wide as the trigger, and at least 320px; on mobile, screen width minus 2rem.
- Spacing: panel padding 12px; 8px between title, search, list and footer.
- Position: opens below the trigger when there is room, otherwise above it (standard collision flip). Never off-screen, and the page never scrolls to make room.
- Large lists: load the first 200 from the server and search on the server; say so in the footer.

### On/off filters
A filter that is only on or off ("Needs a volunteer") is a pill in the same style as the list picker's trigger, with no chevron and no panel (Tru-Optic `MoreFiltersButton` in `src/components/search/SearchBar.tsx`).
- Off: muted text. On: primary tint with a ring. It has `aria-pressed`.
- It counts as a filter: when on, it shows as a chip in the active-filter row, and `Clear` turns it off.

### After applying (filters)
Every filter toolbar (tables, calendars, search pages) shows the active filters as removable chips under the toolbar, plus one `Clear` for all.
- A search box in the toolbar counts as a filter: its text shows as a chip too ("Search: Cohen"), and `Clear` clears it.
- `Clear` is the only clear-everything control. Don't add a separate "Clear search and filters" link.
- A result count ("1–25 of 180") is not a filter and stays as it is.

## 2a. Simple select (one pick)

Reference: Tru-Optic `src/components/ui/select.tsx` (shadcn `Select`), e.g. "All actions / Additions / Removals" on the Community page. The list looks the same everywhere; the trigger follows the place (box in forms, pill in toolbars). Only theme colours and fonts differ between apps.

Look:
- Trigger depends on where it sits, like the list picker's:
  - In a form: a box, full width of its slot, 36px tall (44px on touch, see §5), rounded corners, input border, the picked value on the left and a faded chevron on the right. Focus: primary ring.
  - In a toolbar: the same pill as the filter pills (icon, `Label: value`, chevron, e.g. "Color by: Room"), so a toolbar has one look. Only the list that opens is the simple select's.
  - Outside forms, a simple select is always a pill (toolbars, table footers such as "Rows per page: 50").
  - A setting always has a value, so its pill stays muted at rest and is tinted only while open. Settings never appear in the active-filter chip row, and `Clear` never resets them.
  - Keep the label short so `Label: value` fits ("Match: All filters", not "How filters combine: Match all filters").
- List: opens below the trigger on the popover surface, at least as wide as the trigger.
- Rows: the label with a check mark on the left of the picked row, picked label in semibold. The accent background marks only the row under the pointer or keyboard; when the list opens, the keyboard position starts on the picked row, so it shows highlighted at first.

Behaviour:
- Picking a row applies at once (setting) or sets the field's value (form), and closes the list. No search, no Apply.

When: settings that apply at once (rows per page, how filters combine, "Color sessions by"), and form fields with one pick from a fixed list of up to 4. Everything else uses the list picker.

In Misameach: add shadcn `Select` (Base UI) and copy Tru-Optic's classes; don't use `NativeSelect` or the custom `SingleSelect`.

## 3. Searchable picker (pick or create)

Reference: Tru-Optic `src/components/tags/TagSelector.tsx`.
- Button trigger with an icon and an action label ("Add Tag", "Assign coordinator").
- Search box with a clear (✕) button. Placeholder `Search <noun>...`, or `Search or create <noun>...` when the user may create.
- Enter picks the exact match, or creates a new item when there is none and the user is allowed to.
- Picking acts at once (no Apply). Escape closes.

## 3a. Add-to-list picker

For adding one more item to a list shown above it (assign a coordinator, add a member). Looks like the list picker, single.
- The trigger always shows its action as a placeholder: `Assign a coordinator…`. It never shows a picked name; the name goes into the list.
- Picking adds the item at once and the trigger resets. No Apply, no `Clear all`.
- Items already in the list are left out. When none are left, hide the picker.
- Removing is done in the list itself (a `Remove` button on each item), not in the picker.

## 4. Chips (`ChoiceChips`)

Misameach's chips, kept as they are, for one or several picks.
- Rounded-full buttons, `h-9 pointer-coarse:h-11` (36px desktop, 44px touch), `font-medium` (not semibold), in a wrapping row. Same sizing and weight as buttons and inputs.
- Picked: filled with the primary colour, primary-foreground text.
- Not picked: muted background with a 1px border in the primary colour (the same colour as a picked chip's fill), so every option reads as clickable.
- Built on a toggle group: each chip has `aria-pressed`, and the group has a label.

## 5. Quality bar for all of the above

- Hover, pressed, focus and disabled: follow `../states.md`.

- Heights on desktop: every select and dropdown trigger (filter pill, simple select box in toolbars and forms, form picker box) and the panel buttons are 36px; list rows are 32px. On touch screens all of them are 44px. Decide by pointer type (Tailwind `pointer-coarse:`), not screen width. The same sizes apply on public pages and staff screens; the page type never changes a size.
- Every control has a visible label or an `aria-label`. Icon-only buttons have an `aria-label`.
- Keyboard (WAI-ARIA listbox and select patterns):
  - Trigger: Enter, Space or Arrow Down opens.
  - List picker: focus starts in the search box; Arrow Down moves into the list and Arrow Up from the first row returns to the search box; Arrow Up/Down move through the rows, Home/End jump to the ends; Space or Enter on a row picks or unpicks it; Enter in the search box does nothing; typing a letter while on a row moves focus to the search box and types it there; Tab reaches `Clear all` and `Apply`; Escape closes and discards the draft.
  - Simple select: Arrow Up/Down move; Enter or Space picks and closes; typing a letter jumps to the first matching item; Escape closes without change.
- Colours from theme tokens only. Brand changes the tokens, not this behaviour.

## 5a. Base UI notes (Misameach)

- Base UI's `data-selected` attribute has no value, so a Tailwind `data-[selected]:` style for the picked row does not match. Style the picked label with `aria-selected:` instead.
- Measure row and trigger heights in the browser; don't trust the class names.

## 6. Wording

| Place | Text |
| --- | --- |
| Search placeholder | `Search <plural noun>...` |
| Search finds nothing | `No results` |
| Nothing to choose yet | `No <plural noun> yet.` (specific to the list) |
| Clear in panel | `Clear all` |
| Clear active filters | `Clear` |
| Status | `<n> of <total> selected` / `Top <n> of <total> — search to narrow` |
| Commit | `Apply` |
