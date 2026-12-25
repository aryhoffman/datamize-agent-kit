---
name: datamize-ui
description: Datamize's UI/UX rules for web apps. Use when building, changing or reviewing any screen: page layout and navigation, controls that pick from a list (select, filter, chips), data tables, list and card sections, forms, buttons, dialogs and sheets, loading, empty and error states, toasts, type, spacing and colour tokens, wording and date formats, accessibility, or a UI review.
---

# Datamize UI rules

Apps differ only in theme tokens (colours, fonts, brand accent), never in how a control looks or behaves. Follow the rules exactly; don't redesign them.

## Rules are stack-neutral

The reference files state each rule as a design value (sizes in px, theme token names, behaviour), whatever the framework or styling system. Before writing UI code:

1. Find the app's UI stack in its `AGENTS.md` or `docs/DESIGN_DECISIONS.md`.
2. If there is a matching file in `references/stacks/` (for example `tailwind-shadcn.md` for Tailwind CSS with shadcn/ui), read it: it says how to write each rule in that stack.
3. If there isn't, write the rules with the app's own components and styling, and offer to add a `references/stacks/<stack>.md` file so the next change is consistent.

## Rule status

Every reference file starts with a `Status:` line.

- **decided** (with a date): agreed with the product owner for the apps in use. Follow exactly.
- **default**: the standard Datamize answer, recorded so every app starts the same way, but not yet reviewed against a specific app. Follow it when the app has nothing of its own for that case. If the app already has an established pattern, keep the app's and say so. When you use a default, tell the user in your reply, so they can promote it to decided.

## Which file to read

| You are working on | Read |
| --- | --- |
| Anything that picks from a list: dropdown, select, filter pill, multi-select, chips, tiles, radio cards, "add to list" picker, filter toolbar and its active-filter chips | `references/controls/select.md` |
| A table of records: toolbar, paging, sorting, rows, empty state, phone layout, column picker, bulk actions | `references/controls/data-table.md` |
| Hover, pressed, keyboard focus or disabled state of any control | `references/states.md` |
| Any button: height, variants, icon buttons, loading, footer order, delete confirms, buttons on dark surfaces | `references/buttons.md` |
| Font sizes, weights, spacing between sections, cards and rows, or category/badge colours | `references/tokens.md` |
| How to write any rule in the app's framework and styling system | `references/stacks/<stack>.md` (e.g. `tailwind-shadcn.md`) |
| A page section or list that is not a data table (Today, waiting lists, feeds): cards, rows, times, dates, badges | `references/lists.md` |
| A date, time, date range or time range picker; a calendar input; scheduling fields | `references/controls/date-time.md` |
| A form: labels, field spacing, errors, required markers, sections, responsive layout, submit actions | `references/controls/forms.md` |
| App shell, page header, content width, grid, detail pages, scrolling | `references/layout.md` |
| Sidebar items, grouping, badges, breadcrumbs, mobile bottom nav, active-state logic | `references/navigation.md` |
| Loading, skeletons, empty states, error states, toasts, alerts and banners | `references/feedback.md` |
| Dialogs, sheets, popovers, tooltips, menus: which one and how they behave | `references/overlays.md` |
| Colour roles, radius, shadows, motion, z-index, breakpoints, icons, dark mode | `references/foundations.md` |
| Wording, capitalisation, error text, dates, money, numbers, plurals, RTL | `references/content.md` |
| Accessibility checks and what the component library doesn't do for you | `references/accessibility.md` |
| Charts, stat cards, KPI tiles, dashboards, sparklines | `references/controls/charts.md` |
| File upload: dropzone, inline file input, avatar/photo upload | `references/controls/file-upload.md` |
| Drag-and-drop reordering of lists or moving items between containers | `references/controls/drag-and-drop.md` |
| Rich text editor: toolbar, content model, display mode | `references/controls/rich-text.md` |
| Printing and PDF export: print styles, export button | `references/controls/printing.md` |
| "Review this screen", finishing UI work, before a PR that changes screens | `references/review.md` |

Read the whole file before writing code, and follow its checklist ("Which control") to choose the control. A screen usually needs several files (a list page: `layout.md`, `lists.md` or `data-table.md`, `feedback.md`).

## Enforcement scripts

| Script | What it does | When to run |
| --- | --- | --- |
| `scripts/audit-ui.sh src --since=<base branch>` | **Tailwind + JSX apps only.** Static grep checks: hardcoded colours, arbitrary px values, `dark:` classes when dark mode is off, `<div onClick>`, positive `tabIndex`, `user-scalable=no`, raw HTML form elements, placeholder-as-label, icon buttons without `aria-label`, inline style attributes, console.log/debugger, z-index outside token scale, multiple h1 per file. Exits non-zero on failure. With `--since`, only the lines this branch adds are checked; without it, the whole app. | After finishing UI work, before committing (preflight runs it too). Other stacks: do the same checks by reading the code. |
| `scripts/a11y-audit.spec.ts` | Any web app. Playwright + axe-core: WCAG 2.2 AA axe scan at 1280px and 390px, checks skip link, single `h1`, `<html lang>`, `<main>` landmark, and keyboard focus visibility. | Before a PR that changes screens. Copied into the app; run with `npx playwright test e2e/a11y-audit.spec.ts`. Set env vars: `BASE_URL` (default `http://localhost:5173`), `APP_NAME`, `ROUTES` (comma-separated, default `/`). |

### Environment variables for `audit-ui.sh`

- `DATAMIZE_DARK_MODE=1` — skip the `dark:` class check for apps that have a dark theme. Set it once for the app, under `env` in its `.claude/settings.json`, so preflight sees it.
- `DATAMIZE_STRICT_COMPONENTS=1` — promote the raw HTML element warning to a failure.

### Setup for `a11y-audit.spec.ts` (per app)

Copy it to the app's `e2e/` folder: Playwright runs only tests inside the app. The steps are in `datamize-testing`, "Browser tests". Set `ROUTES` to every distinct layout in the app.

## When a rule doesn't cover your case

Stop and ask the user. Don't invent a rule, don't copy a pattern from another app, and don't add an option that lets each screen decide. When the user answers, the answer belongs in the reference file, so tell them which file and section it fits.

## Not decided yet

Match the nearest existing screen in the same app and say in your reply that the area has only a default or no rule:
- `charts.md`, `file-upload.md`, `drag-and-drop.md`, `rich-text.md` and `printing.md` are **default** — standard industry rules, not yet used in an app.
- Icons beyond the defaults in `foundations.md` have no rule.
- Buttons are decided: variants and meaning, height, footer order (Cancel left, action right), loading, and delete confirms are all in `references/buttons.md`. Don't treat them as open.

## Always

- Theme tokens only (`primary`, `muted-foreground`…); no raw colours or one-off pixel values.
- Dark mode is off unless the app has it. Don't write dark-only styles for an app without a dark theme; `foundations.md` says how to add one when asked.
- Meet WCAG 2.2 AA: text contrast 4.5:1, visible keyboard focus, every control labelled, full keyboard use, `prefers-reduced-motion` respected (`accessibility.md`).
- Every screen that shows data handles loading, empty, error and content (`feedback.md`).
- Use the app's component library (its button, dialog, select…), never raw elements or `div`s for controls.
- Check every changed screen at 1280px and 390px, with the keyboard only; report what was and wasn't checked (`review.md`).
- In a Tailwind + JSX app, run `scripts/audit-ui.sh src --since=<base branch>` after finishing UI work and fix every failure before committing. Leave problems in older code alone unless asked.
- Before a PR that changes screens, run the accessibility audit: `npx playwright test e2e/a11y-audit.spec.ts`. Zero serious or critical axe findings.
