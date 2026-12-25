# Accessibility

Status: decided (2026-12-21) (2026-12-17). Target: WCAG 2.2 AA. Component-level keyboard and ARIA behaviour comes from the app's accessible component library, so use its components rather than building controls. This file lists what the library does not do for you.

## Structure

- One `h1` per page; a page with no visible title gets a screen-reader-only one. Headings go down one level at a time (`h1` → `h2` → `h3`); pick the level for structure, the look from `tokens.md`.
- Landmarks: `header`, `nav` (labelled when there is more than one), `main` (one per page, `id` for the skip link), `footer`.
- First focusable element is a "Skip to content" link.
- Page `<title>` is "Page name – App name" and changes with every route. On route change, move focus to the page's `h1` (or announce the new page), so keyboard and screen reader users know the page changed.
- `<html lang>` is set. Content in another language gets its own `lang`.
- Real elements first: `button` for actions, `a` for navigation, `ul` for lists, `table` for tables. `div` with a click handler is a bug.

## Keyboard

- Everything works with Tab, Shift+Tab, Enter, Space, arrow keys (inside menus, tabs, lists, calendars), and Escape (closes the top overlay).
- Tab order follows the visual order. No positive `tabindex`.
- Focus is always visible (`states.md`) and is never hidden behind a sticky bar or an overlay (WCAG 2.4.11): sticky headers keep `scroll-padding-top` equal to their height.
- No keyboard traps; overlays trap focus on purpose and release it on close (`overlays.md`).
- Any action available by drag is also available by click or keys (move up/down buttons, a picker).
- A third-party widget's markup is yours: run axe on each of its views and popups, and check that Tab and Escape don't activate its items.

## Targets and touch

- Controls are at least 36px high with a mouse and 44px with touch (`buttons.md`). The absolute floor is 24 by 24px (WCAG 2.5.8), including spacing; icon-only controls and inline checkboxes are the usual failures. Make the tap area larger than the icon with padding, not the icon.
- Space between neighbouring targets: at least 8px.

## Colour and contrast

- Text 4.5:1; large text (24px, or 19px bold) and meaningful icons and control borders 3:1. This includes placeholder text, disabled-looking text that still carries information, text on badges, and text on images.
- Focus ring 3:1 against the background and against the control.
- Colour never alone: errors have text, status badges have words, charts have labels or patterns.
- Links in running text are distinguishable without colour (underline).

## Forms

- Every field has a visible `label` tied with `for`/`id`; placeholders are examples, never labels.
- Error text is tied to its field with `aria-describedby`, the field has `aria-invalid="true"`, and the form's error summary links to each field (`forms.md`).
- Required fields use the marker in `forms.md` plus `aria-required` or `required`.
- Set `autocomplete` on personal data fields (name, email, phone, address) and the right `inputmode` and `type` (`email`, `tel`, `numeric`) for mobile keyboards.
- Group radios and checkboxes in a `fieldset` with a `legend`.
- Don't clear a form on error. Keep what the user typed.

## Dynamic content

- Toasts and status messages go in a live region (`role="status"`); errors that need attention use `role="alert"` (`feedback.md`).
- A list that filters or loads announces the new count ("12 results") in a polite live region.
- Loading regions use `aria-busy`. Skeletons are hidden from screen readers (`aria-hidden`), with one visible-to-AT "Loading…" text.
- Icon-only buttons have `aria-label`; decorative icons have `aria-hidden`; images have `alt` text that says what the image shows, or `alt=""` if decorative.
- Anything that appears on hover also appears on focus and on touch.

## Motion, zoom and text

- Respect `prefers-reduced-motion` (`foundations.md`). Nothing flashes more than 3 times a second.
- Layout survives 200% browser zoom and 320px width with no sideways scrolling (except tables and code), and text spacing changes.
- Font sizes in `rem`. Never block pinch zoom (`user-scalable=no`).
- Timeouts (sessions, sign-in) warn the user first and let them extend.

## Tables

- `th` with `scope`; sortable headers use `aria-sort` (`data-table.md`); a `caption` or an `aria-label` names the table.
- The phone card view keeps the same information and the same reading order.

## How to check

1. Keyboard only through every changed screen.
2. Automated: run `axe` through Playwright on every changed page at 1280px and 390px; zero serious or critical findings.
3. Zoom to 200% and look at 320px width.
4. Spot-check with a screen reader (VoiceOver) for new patterns: dialog, form with errors, a changed list.
5. Report what was checked and what was not.
