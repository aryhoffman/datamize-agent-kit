# Date and time pickers

Status: decided (2026-12-21). Use the browser's native date and time inputs inside the app's labelled field; no calendar pop-up component.

## Contents

- Which control
- Layout
- Behaviour
- Contextual information
- Validation
- Accessibility
- When to use a custom calendar component
- Calendar grid views (week / day / month)

## Which control

| Need | Use |
|---|---|
| A single date (birth date, event date, deadline) | Native `type="date"` input in a labelled field |
| A single time (start, end) | Native `type="time"` input in a labelled field |
| A date range (start → end, "from" → "until") | Two separate date inputs side by side, not a single range widget |
| A start/end time pair | Two time inputs side by side, 12px apart, at most 320px wide in total |
| Picking from a few known dates (today, tomorrow, upcoming days) | Choice chips (`select.md`) for the quick picks, plus a date input labelled "Another date" for anything else |
| A date-time (date + time together) | Date input and time input(s) in separate fields, never combined into one input |
| Month or year only (reports, filters) | Native `type="month"` input or a select dropdown — not a full date picker |

Do not use a custom calendar pop-up unless the product owner asks for one. The native picker works on every platform, is accessible out of the box, and needs no extra dependency.

## Layout

- Date and time fields follow all rules in `forms.md`: a visible label, the app's field wrapper, blur validation, error text with `aria-describedby`.
- A date input is 160px wide (never wider than its container) — wide enough for the date and the picker icon, not wider.
- A time input is 128px wide (never wider than its container).
- A start/end time pair sits in two columns 12px apart, at most 320px wide in total.
- A date range (two date inputs) uses the same two-column grid, or stacks vertically if labels need explanation ("Start date" / "Repeat until").
- Labels are plain nouns: "Date", "Start", "End", "Birth date", "Another date", "Until". Never "Select a date" or "Pick a time".

## Behaviour

### Date input

- Use the `min` and `max` attributes to constrain the range when the domain requires it: an "until" date has `min` set to the start date; a birth date has `max` set to today.
- When a date is paired with quick-pick chips (today, this week), selecting a chip sets the date input's value; typing a date in the input deselects the chip. Both paths write to the same state.
- Format: the native input uses the browser's locale format. Display the stored value elsewhere (cards, lists, tables) using the app's date format from `content.md` (`Nov 12`, or `Oct 13, 2024` if not this year).

### Time input

- When the user sets a start time, auto-calculate the end time by preserving the previous duration (or default to 60 minutes if there is no previous span). The user can still change the end time.
- Validate that end is after start. Show the error inline below the pair, in 14px `destructive` text with `role="alert"`. Example: "The end has to be after the start."
- The app decides 12-hour or 24-hour display once (`content.md`). The native `type="time"` follows the browser's locale; this is acceptable.

### Date range

- The "until" or "end date" input has `min` set to the start date value, so the browser prevents picking an earlier date.
- If the start date changes to after the end date, clear the end date and show the error from `forms.md`.

## Contextual information

- When other events overlap the chosen date and time, show a contextual note below the time fields: a `muted` box with the control radius, 12px × 8px padding and 14px text, with `role="status"`. State the conflict plainly ("Also on then: Craft workshop (Art room)") and say the user can still save.
- Do not block saving on a time conflict unless the domain requires it. Show the note, let the user decide.

## Validation

All rules from `forms.md` apply. Specific additions:

| Check | When | Message |
|---|---|---|
| Required date empty | On blur and on submit | "Date is required." |
| Required time empty | On blur and on submit | "Start time is required." / "End time is required." |
| End before start | On blur of either time field | "The end has to be after the start." |
| End date before start date | On blur of end date | "The end date must be after the start date." |
| Date outside allowed range | On blur | "Date must be [on or after / on or before] [formatted date]." |
| Invalid date (manual entry) | On blur | "Enter a valid date." |

- The submit button follows `forms.md`: disabled until all required fields (including date/time) are valid. Inline errors explain what is missing.

## Accessibility

- Native date and time inputs are accessible by default: they have built-in keyboard support, screen reader labels from the field's label, and mobile-optimised pickers.
- Do not add `placeholder` to date or time inputs — the browser shows its own format hint.
- Tie error messages to the field with `aria-describedby` and set `aria-invalid="true"` on the field (`forms.md`).
- Time conflict notes use `role="status"` so screen readers announce them without interrupting.
- When using choice chips alongside a date input, both controls must be keyboard-accessible and the relationship clear: group them in a `fieldset` with a `legend` if they set the same value, or use distinct labels ("Which day" for chips, "Another date" for the input).

## When to use a custom calendar component

Stay with native inputs unless the product owner asks for a calendar and one of these applies:
- The user needs to see which dates have events before picking (a scheduling calendar view).
- The user picks date ranges frequently and dragging across a calendar grid is faster.
- The app needs inline month/week views (not a picker, but a calendar page).

If a custom calendar is added, it must meet the WAI-ARIA APG date picker pattern: arrow keys move between days, month navigation, `aria-selected` on the chosen date, and the grid uses `role="grid"` with `role="gridcell"`. Use the component library's accessible calendar rather than building one.

## Calendar grid views (week / day / month)

When the app shows a calendar page (weekly schedule, day view, month overview), follow these layout rules:

### Day-column headers

- Pad each header cell 8px top and bottom, 12px left and right, so text never touches the border.
- Use 14px medium `muted-foreground` text, centred.
- Give the header row a subtle background (`muted` at 50%) to separate it visually from the time-slot grid.

### Today highlight

- Today's column gets `primary` at 5% as a full-column tint.
- Today's date label is semibold in `primary`; optionally put the number in a 28px filled `primary` circle with `primary-foreground` text, centred.

### Time gutter

- Time labels ("8:00 AM") align to the top of their row, 4px down.
- Right-aligned, 12px from the grid line.
- 12px `muted-foreground` text.

### Grid lines

- All borders use the `border` token; no raw colours.
- Header: a 1px bottom border.
- Hour lines: 1px `border`; half-hour lines: 1px `border` at 50% (lighter).

### Event blocks

- Event blocks sit inside the grid cell with 8px × 4px padding, a small radius, 12px text cut off with an ellipsis, and a category colour from the token scale.
- Overlapping events side-by-side: divide the column width equally. Never stack one on top of another hiding content.
- On phone widths, switch to a day or agenda view rather than squeezing a 7-column grid.

### Keyboard

- Support `T` (today), `D` (day view), `W` (week), `M` (month), `A` (agenda) as keyboard shortcuts. Show the hint once in a banner or tooltip on first visit.
- Arrow keys navigate between days; Enter or click on a cell opens the create/edit form.

### Accessibility

- The grid uses `role="grid"` with `role="gridcell"` per WAI-ARIA APG.
- Today's cell has `aria-current="date"`.
- Each event block is a focusable element (`tabindex="0"` or a link/button) with an accessible name: "Event name, date, time".
