# Feedback: loading, empty, error, toasts, alerts

Status: decided (2026-12-21) (2026-12-17). Already decided and still valid: table empty texts (`controls/data-table.md`), form errors, toasts after a form save and the multi-step error box (`controls/forms.md`), button loading (`buttons.md`). This file covers everything else and ties them together.

## Pick the feedback

| Situation | Use |
|---|---|
| Something the user did succeeded and they stay on the page | Toast (`sonner`), 4 seconds |
| Something the user did failed (simple action) | Destructive toast that stays until closed, with the reason and what to do |
| A field is wrong | Inline under the field (`forms.md`), never a toast. Submit button stays disabled until all required fields are valid; no tooltip on the disabled button — the inline messages already explain what is missing |
| A problem about the whole form, step or section | Inline alert at the top of it, `role="alert"` |
| A condition the user should know while they work (read-only, trial ending, offline) | Banner at the top of the page or card, closable only if it can safely be ignored |
| The user is about to do something hard to undo | Confirm dialog (`buttons.md`, `overlays.md`) |
| Information that never changes | Plain text or a hint under the field, not an alert |

## Loading

- **Page or section loading its first data:** skeleton blocks that match the final layout (same card, same row heights), no layout jump when data arrives. Show a skeleton only after 200ms; faster loads show nothing.
- **Reloading data already on screen** (filter change, next page): keep the old content, dim it slightly (60% opacity), and show a thin progress bar or small spinner at the top of the card. Do not blank the list.
- **A button action:** spinner inside the button, label stays, button disabled (`buttons.md`).
- **Unknown wait over 10 seconds:** say what is happening ("Importing 240 rows…") and offer Cancel if it can be cancelled.
- A full-page spinner is for the first load of the whole app only.
- The loading state is announced: the region has `aria-busy="true"` while loading.

## Empty

Two kinds, different text and different jobs.

| Kind | Meaning | What to show |
|---|---|---|
| First use | Nothing exists yet | A muted icon, one line saying what this place is for, and the one action that creates the first item (`default` or `cta` button): "No events yet. Add the first event." |
| No results | Items exist, but search or filters hide them | One line and the way back: "Nothing matches. Clear the search or filters." with a `Clear filters` button |

- Tables keep their own text (`data-table.md`: `Nothing to display.` / `Nothing matches…`); a table that can have a first-use state may use the first-use pattern above instead of `Nothing to display.`
- Empty text says what to do, not what is missing: not "No data".
- An empty card or section shows its section label and its empty line; it does not disappear, unless the product owner decides otherwise.

## Error

- **Data failed to load:** replace only the part that failed, not the page. Show what happened in plain words, and a `Try again` button. Keep the rest of the page working.
- **Page not found / no access:** a short page with a heading ("We can't find that page" / "You don't have access to this page") and one link back. Never show a blank page or a raw error.
- **Unexpected error (crash):** an error boundary around each page area shows "Something went wrong" with `Try again` and `Go to <home>`. Log the technical detail (`datamize-app-architecture`); the user never sees stack traces, SQL or IDs.
- Error text pattern: what happened, then what to do. "Couldn't save the event. Check your connection and try again." Not: "Error 500", not "Oops!".
- Offline: a banner "You're offline. Changes will be saved when you reconnect." only if the app really does that; otherwise "You're offline. Reconnect to save changes."

## Toasts

- Bottom-right on desktop, top-centre on phones (so the keyboard never covers them). One at a time per message; a new one replaces the old; at most 3 stacked.
- Short sentence with a full stop: "Profile updated." Name the thing: "Event deleted." not "Success".
- A toast may have one action, used for undo ("Undo"), which should last the 4 seconds. Prefer undo to a confirm dialog for reversible deletes.
- Toasts live in a polite live region (`role="status"`); error toasts use `role="alert"`.
- A toast never holds the only copy of important information (a reference number, a failure the user must fix). That goes on the page.
- **Undo failures need a toast.** When an undo action (from a toast or elsewhere) fails, show a destructive toast with the reason. A silent failure after "Undo" leaves the user thinking the action was reversed when it was not.

## Alerts and banners

| Type | Colour role | Icon |
|---|---|---|
| Info | `info` | circle-info |
| Success | `success` | circle-check |
| Warning | `warning` | triangle-alert |
| Error | `destructive` | circle-x |

- Tinted background, a border in the same hue, dark text at 4.5:1, icon plus a one-sentence message, and an optional action link or button on the right.
- Always icon plus text; never colour alone.
- At most one banner per page; the most important wins.

## Success after big actions

After a multi-step flow (application sent, booking made), show a confirmation page, not a toast: what happened, what happens next, and the reference. Toasts are for small actions.
