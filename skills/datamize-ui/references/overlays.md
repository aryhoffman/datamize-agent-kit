# Overlays: dialog, sheet, popover, tooltip, menu

Status: decided (2026-12-21), extended 2026-12-31 and 2027-01-01. Already decided: dialog panel clipping, spacing, and button variants inside form dialogs (`controls/forms.md`); delete confirms (`buttons.md`); pickers and dropdown panels (`controls/select.md`). This file chooses the overlay and sets the shared behaviour.

## Which overlay

| Need | Use |
|---|---|
| A short decision or a confirmation; a small form (up to about 5 fields) | Dialog |
| A longer form, details of a row, filters on a phone, navigation on a phone | Sheet (side panel from the right; from the bottom on phones) |
| A small panel tied to one control that holds controls (date picker, extra filters) | Popover |
| A list of actions or choices from one button | Menu / dropdown (`select.md` for pickers) |
| A one-line name or hint for an icon or truncated text | Tooltip |
| Anything the user must read or fill in at length | A page, not an overlay |

- No overlay opens from another overlay, except a confirm dialog over a dialog or sheet. If a flow needs a second overlay, it needs a page.
- On phones, dialogs that hold forms become bottom sheets or full-screen pages; a small centred dialog is fine for confirmations only.

## Dialog

| Part | Rule |
|---|---|
| Size | at most 448px (confirmations) or 512px (small forms), never wider; on phones the full width minus 16px each side |
| Header | Title (what will happen or what is being edited), optional one-line description. No decoration |
| Body | Scrolls inside the dialog when tall (at most 85% of the screen height); header and footer stay visible. Only the body scrolls: never the whole dialog, and never a box inside the padding. The scroll area reaches the dialog's side edges and carries the padding itself, so the scrollbar never covers a field or button, with scrollbars always shown or not |
| Footer | Buttons in the order from `buttons.md` (Cancel left, action right); on phones full-width, action on top |
| Close | An X in the top-right corner (labelled "Close"), `Escape`, and Cancel. The X is always present, even when the body or footer already has a Cancel or Close button. Clicking the dim background or pressing `Escape` on a form overlay with unsaved input first asks to confirm (see below) |
| Dim background | Black at 50%, never blurred |

- Titles are verbs for actions ("Delete event?", "Edit customer") and plain names for information.
- **Unsaved input is confirmed before it is lost.** When a form overlay (dialog or sheet) has unsaved input, closing it by clicking the dim background or pressing `Escape` first shows a confirm: message *"What you entered has not been saved."*, a **Keep editing** button (returns to the form) and a destructive **Discard** button (closes, loses the input). The X, Cancel, and a successful save close directly — the guard is only for the two implicit closes (backdrop and `Escape`). A form overlay with no unsaved input closes straight away.
- **An `AlertDialog` that holds an editable field counts as a form overlay.** A plain confirmation with no input (the usual `alertdialog`) may close on the backdrop. But once an `AlertDialog` contains a field the person can type in, it follows the unsaved-input rule above: backdrop and `Escape` ask before discarding.
- **When the action fails, the dialog stays open** and shows the error inline at the top of the body (`role="alert"`); it closes only when the action succeeds. This lets the person read the reason and retry without reopening, and never loses typed input. Do not close the dialog and report the failure only as a toast. The button returns from its "…ing" state so it can be pressed again.
- The primary button names the action ("Delete event", "Save"), never "OK" or "Yes".
- **Mixed footers** — when a dialog or sheet has both destructive actions (Cancel event, Delete) and standard form actions (Cancel, Save), keep them visually separated: destructive buttons on the far left, then a gap that pushes the two groups apart, then Cancel and the primary action on the right. Cancel always means "close without saving" (same as X and Escape), distinct from any destructive action that affects the underlying record.

  ```
  [Cancel event]  [Undo]                    [Cancel]  [Save]
  ← destructive / secondary                 ← dismiss + primary →
  ```

## Sheet

- Right-side sheet: full width on phones, at most 448px from the `sm` breakpoint (576px for detail content). Bottom sheet on phones: up to 85% of the screen height, with a grab handle and rounded top corners (card radius).
- Same header, body and footer rules as a dialog. The footer with the actions stays visible while the body scrolls.
- The corner **Close** X is shown even when the sheet has its own Close or Cancel button in the body or footer; on a phone the X is the expected way out, so don't hide it.
- Opening a sheet does not change the URL, unless the user may want to share or return to it (a row's detail), in which case it gets its own URL.

## Popover and tooltip

- Popover: opens on click or Enter, never on hover. Closes on `Escape`, outside click, and when focus leaves. Width fits content, at most 320px.
- Tooltip: opens on hover and on keyboard focus after about 300ms; text only, one short line, no links or buttons. The same information must exist somewhere else for touch users (a tooltip is never the only place for a label or an instruction).
- Panels keep 8px from the viewport edge and flip to the other side when they do not fit.

## Behaviour for every overlay (accessibility)

- Opens with focus moved inside: to the first field, or to the least destructive button in a confirmation (Cancel). Focus is trapped inside a dialog or sheet while open.
- On close, focus returns to the control that opened it.
- Roles and names: `role="dialog"` (or `alertdialog` for confirmations) with `aria-labelledby` on the title and `aria-describedby` on the description. Use the component library's Dialog, Sheet, Popover; never build one from `div`s.
- Page behind: scrolling is locked, and the background is inert (not reachable by keyboard or screen reader).
- Layers and animation follow `foundations.md`.
- Test at 390px with the keyboard open: the focused field and the submit area stay visible.
