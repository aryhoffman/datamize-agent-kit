---
name: datamize-ui
description: Datamize's decided UI rules for web apps (Tru-Optic, Misameach). Use when building or changing any control that picks from a list (dropdown, select, filter, multi-select, chips, tiles, radio cards), a filter toolbar, a data table, a list or card section on a page, a button, font sizes and spacing, or the hover, pressed, focus or disabled look of any control.
---

# Datamize UI rules

These rules are decided with the product owner. Follow them exactly; don't redesign them. Apps differ only in theme tokens (colours, fonts), never in how a control looks or behaves.

## Which file to read

| You are working on | Read |
| --- | --- |
| Anything that picks from a list: dropdown, select, filter pill, multi-select, chips, tiles, radio cards, "add to list" picker, filter toolbar and its active-filter chips | `references/controls/select.md` |
| A table of records: toolbar, paging, sorting, rows, empty state, phone layout, column picker, bulk actions | `references/controls/data-table.md` |
| Hover, pressed, keyboard focus or disabled state of any control | `references/states.md` |
| Any button: height, variants, icon buttons, loading, footer order, delete confirms, buttons on dark surfaces | `references/buttons.md` |
| Font sizes, weights, spacing between sections, cards and rows, or category/badge colours | `references/tokens.md` |
| A page section or list that is not a data table (Today, waiting lists, feeds): cards, rows, times, dates, badges | `references/lists.md` |
| A form: labels, field spacing, errors, required markers, sections, responsive layout, submit actions | `references/controls/forms.md` |

Read the whole file before writing code, and follow its checklist ("Which control") to choose the control.

## When a rule doesn't cover your case

Stop and ask the user. Don't invent a rule, don't copy a pattern from another app, and don't add an option that lets each screen decide. When the user answers, the answer belongs in the reference file, so tell them which file and section it fits.

## Not decided yet

These have no rule yet. Match the nearest existing screen in the same app, and say in your reply that the area has no rule:
- feedback (toasts, empty/loading/error states outside tables), the content and layout of dialogs, page layout (beyond sections), icons other than icon buttons, colour tokens other than the category colours in `tokens.md`.
- Buttons are decided: variants and meaning, height, footer order (Cancel left, action right), loading, and delete confirms are all in `references/buttons.md`. Don't treat them as open.

## Always

- Theme tokens only (`bg-primary`, `text-muted-foreground`…); no raw colours or one-off pixel values.
- Meet WCAG 2.2 AA: text contrast 4.5:1, visible keyboard focus, every control labelled, full keyboard use, `prefers-reduced-motion` respected.
- Check every changed screen at 1280px and 390px, with the keyboard only.
