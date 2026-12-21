# Date and time pickers

Status: decided (2026-12-21). Reference implementation: Misameach `src/components/events/event-form.tsx` (native date and time inputs inside `Field` / `FieldLabel`), `src/components/family-fields.tsx` (birth date). No calendar pop-up component is in use; both apps use the browser's native picker.

## Which control

| Need | Use |
|---|---|
| A single date (birth date, event date, deadline) | Native `<Input type="date">` inside a `Field` with a `FieldLabel` |
| A single time (start, end) | Native `<Input type="time">` inside a `Field` with a `FieldLabel` |
| A date range (start → end, "from" → "until") | Two separate date inputs side by side, not a single range widget |
| A start/end time pair | Two time inputs in a `grid grid-cols-2 gap-3` row, max-width `max-w-xs` |
| Picking from a few known dates (today, tomorrow, upcoming days) | `ChoiceChips` for the quick picks, plus a date input labelled "Another date" for anything else |
| A date-time (date + time together) | Date input and time input(s) in separate fields, never combined into one input |
| Month or year only (reports, filters) | Native `<Input type="month">` or a select dropdown — not a full date picker |

Do not use a custom calendar pop-up unless the product owner asks for one. The native picker works on every platform, is accessible out of the box, and needs no extra dependency.

## Layout

- Date and time fields follow all rules in `forms.md`: visible `FieldLabel`, `Field` wrapper, blur validation, error text with `aria-describedby`.
- A date input is `w-40 max-w-full` (160px) — wide enough for the date and the picker icon, not wider.
- A time input is `w-32 max-w-full` (128px).
- A start/end time pair sits in a two-column grid: `grid max-w-xs grid-cols-2 gap-3`.
- A date range (two date inputs) uses the same two-column grid, or stacks vertically if labels need explanation ("Start date" / "Repeat until").
- Labels are plain nouns: "Date", "Start", "End", "Birth date", "Another date", "Until". Never "Select a date" or "Pick a time".

## Behaviour

### Date input

- Use the `min` and `max` attributes to constrain the range when the domain requires it: an "until" date has `min` set to the start date; a birth date has `max` set to today.
- When a date is paired with quick-pick chips (today, this week), selecting a chip sets the date input's value; typing a date in the input deselects the chip. Both paths write to the same state.
- Format: the native input uses the browser's locale format. Display the stored value elsewhere (cards, lists, tables) using the app's date format from `content.md` (`Nov 12`, or `Oct 13, 2024` if not this year).

### Time input

- When the user sets a start time, auto-calculate the end time by preserving the previous duration (or default to 60 minutes if there is no previous span). The user can still change the end time.
- Validate that end is after start. Show the error inline below the pair: `text-sm text-destructive` with `role="alert"`. Example: "The end has to be after the start."
- The app decides 12-hour or 24-hour display once (`content.md`). The native `type="time"` follows the browser's locale; this is acceptable.

### Date range

- The "until" or "end date" input has `min` set to the start date value, so the browser prevents picking an earlier date.
- If the start date changes to after the end date, clear the end date and show the error from `forms.md`.

## Contextual information

- When other events overlap the chosen date and time, show a contextual note below the time fields: `rounded-lg bg-muted px-3 py-2 text-sm` with `role="status"`. State the conflict plainly ("Also on then: Craft workshop (Art room)") and say the user can still save.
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

- Native date and time inputs are accessible by default: they have built-in keyboard support, screen reader labels from the `FieldLabel`, and mobile-optimised pickers.
- Do not add `placeholder` to date or time inputs — the browser shows its own format hint.
- Tie error messages to the field with `aria-describedby` and set `aria-invalid="true"` on the field (`forms.md`).
- Time conflict notes use `role="status"` so screen readers announce them without interrupting.
- When using choice chips alongside a date input, both controls must be keyboard-accessible and the relationship clear: group them in a `fieldset` with a `legend` if they set the same value, or use distinct labels ("Which day" for chips, "Another date" for the input).

## When to use a custom calendar component

Stay with native inputs unless the product owner asks for a calendar and one of these applies:
- The user needs to see which dates have events before picking (a scheduling calendar view).
- The user picks date ranges frequently and dragging across a calendar grid is faster.
- The app needs inline month/week views (not a picker, but a calendar page).

If a custom calendar is added, it must meet the WAI-ARIA APG date picker pattern: arrow keys move between days, month navigation, `aria-selected` on the chosen date, and the grid uses `role="grid"` with `role="gridcell"`. Use a component library's calendar (e.g. `react-day-picker`, Radix or Base UI calendar) rather than building one.

## Calendar grid views (week / day / month)

When the app shows a calendar page (weekly schedule, day view, month overview), follow these layout rules:

### Day-column headers

- Pad each header cell `py-2 px-3` so text never touches the border.
- Use `text-sm font-medium text-muted-foreground` and centre the text.
- Give the header row a subtle background (`bg-muted/50`) to separate it visually from the time-slot grid.

### Today highlight

- Today's column gets `bg-primary/5` as a full-column tint.
- Today's date label uses `font-semibold text-primary`; optionally wrap the number in a small filled circle (`size-7 rounded-full bg-primary text-primary-foreground inline-flex items-center justify-center`).

### Time gutter

- Time labels ("8:00 AM") align to the top of their row (`align-top`, `pt-1`).
- Right-pad from the grid line: `pr-3 text-right`.
- Use `text-xs text-muted-foreground`.

### Grid lines

- All borders use the `border-border` token; no raw colours.
- Header bottom border: `border-b`.
- Hour lines: `border-t border-border`; half-hour lines: `border-t border-border/50` (lighter).

### Event blocks

- Event blocks sit inside the grid cell with `px-2 py-1 rounded-md text-xs truncate` and a category colour from the token scale.
- Overlapping events side-by-side: divide the column width equally (`grid` or absolute positioning with fractional widths). Never stack one on top of another hiding content.
- On phone widths, switch to a day or agenda view rather than squeezing a 7-column grid.

### Keyboard

- Support `T` (today), `D` (day view), `W` (week), `M` (month), `A` (agenda) as keyboard shortcuts. Show the hint once in a banner or tooltip on first visit.
- Arrow keys navigate between days; Enter or click on a cell opens the create/edit form.

### Accessibility

- The grid uses `role="grid"` with `role="gridcell"` per WAI-ARIA APG.
- Today's cell has `aria-current="date"`.
- Each event block is a focusable element (`tabindex="0"` or a link/button) with an accessible name: "Event name, date, time".
