# Content, wording and formats

Status: decided (2026-12-21) (2026-12-17). Wording for dropdowns is decided in `controls/select.md` (section 6); table counts and empty texts in `controls/data-table.md`; relative dates in `lists.md`. This file covers the rest of the words and formats. An app chooses its language and region once; these rules apply in that language.

## Voice

- Plain, calm, direct, in the user's words. Short sentences. No jargon, no exclamation marks, no jokes in errors, no "Oops", no "Please" before every instruction.
- Say what the user can do, not what the system did. "Add the first event" not "No events found".
- Same thing, same word, everywhere: pick one name for each concept (customer, order, event) and use it in navigation, titles, buttons, messages and emails. Keep the list of terms in the app's `CLAUDE.md` or glossary.
- Show a saved name exactly as it is. Don't add words such as "family" to it, on a screen or in an automatic title.

## Capitalisation and punctuation

- Sentence case everywhere: buttons, titles, menus, tabs, table headers, labels ("Add customer", not "Add Customer").
- Only proper names and the section-label style (uppercase via CSS, `tokens.md`) differ.
- Buttons and labels have no full stop. Sentences (messages, descriptions, toasts) have one.
- Use the real characters: `…` not `...`, `–` for ranges (`6:00–6:45 PM`), `—` for a missing value (`data-table.md`), `’` in running text.

## Buttons and links

- A button names its action with a verb and, when needed, the thing: "Save", "Add event", "Delete customer", "Send application". Never "Submit", "OK", "Yes", "Click here".
- Cancel and Back stay "Cancel" and "Back". Confirm dialogs repeat the action in the button (`overlays.md`).
- Link text makes sense alone ("Go to events · 4 more", not "here").
- Destructive actions say what is lost: "Delete customer. This also removes their 3 orders."

## Labels, hints and errors

- Labels are nouns: "First name", "Start time". Hints are short and under the field: format or reason ("We only use this to contact you").
- Placeholders show an example ("name@example.com"), never the label.
- Error: say what is wrong and how to fix it, in one sentence, next to the problem: "Enter an email like name@example.com." / "Start time must be before end time." Never blame ("You entered…"), never codes.
- Required text: "First name is required." (matches `forms.md`).

## Numbers, money, dates and time

| Thing | Format |
|---|---|
| Numbers | Locale grouping: `1,234`; tabular figures where they line up |
| Money | Currency symbol and two decimals: `$1,234.56` (zero decimals only if the whole app uses whole amounts); right-aligned in tables |
| Percent | `12%`, no space; at most one decimal |
| Date | `Nov 12`; add the year when it is not this year: `Oct 13, 2024`; never `12/11/2024` (it is ambiguous) |
| Date with weekday | `Thu, Nov 12` |
| Time | `4:00 PM` (12-hour in US) or `16:00` (24-hour elsewhere); one choice per app; ranges as `6:00–6:45 PM` |
| Relative | "3 days ago", then the date after 30 days (`lists.md`); future: "in 3 days" |
| Durations | `45 min`, `1 h 30 min` |
| Phone | Grouped and a `tel:` link |
| Missing | `—` |

- Always use one helper per kind (date, money, time) for the whole app, built on `Intl` with the app's locale. No page formats its own.
- Times show the time zone when users or events can be in more than one; otherwise do not.
- Counts use the correct plural: "1 order", "2 orders" (`data-table.md`). Use `Intl.PluralRules`, not "(s)".

## Truncation

- Never cut text that identifies a row (`lists.md`). Names wrap to two lines; `…` only after that.
- Long values that are hard to read (IDs, emails) may be cut in the middle and have the full value available on focus or in a title.

## Emails and notifications

- Same voice and terms as the app. Subject says what happened or what is needed ("Your booking is confirmed"). First line says why the user got the message. One main action button. No reply-needed wording when the address is no-reply.

## Languages and direction

- All visible text lives in one place per language (not scattered in components) when the app has, or may get, more than one language. Do not build sentences by joining pieces ("You have " + n + " items"); use whole messages with placeholders, because word order differs.
- Right-to-left languages (Hebrew, Arabic): use logical utilities (`ms-*`, `me-*`, `ps-*`, `pe-*`, `start-*`, `end-*`, `text-start`) instead of left and right, mirror directional icons (arrows, chevrons), and keep numbers, phone numbers and codes left-to-right inside the text. If an app might become RTL, use logical utilities from the start.
- Leave room: translated text can be 30–50% longer; do not fix widths to the English text.
