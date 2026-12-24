# datamize-ui

Datamize's shared UI/UX rules for Claude Code, used by every Datamize web app so controls look and behave the same everywhere. Apps differ only in theme tokens: colours, fonts and brand accent.

## Register the skill in an app

The kit lives in its own repository (`datamize-agent-kit`). An app picks it up by listing the kit folder in its own `.claude/settings.local.json`. No `package.json` changes are needed.

```json
{
  "permissions": {
    "additionalDirectories": [
      "/path/to/datamize-agent-kit"
    ]
  }
}
```

Use the absolute path to your local clone. `settings.local.json` is per developer, so each person sets their own path.

## Invoke it

Ask Claude in plain words and name the skill:

- "Review this screen against datamize-ui."
- "Build this form following datamize-ui rules."
- "Add a filter toolbar to the members table, using datamize-ui."

The skill also loads on its own when you build or change a screen. Claude reads `SKILL.md`, then reads the whole reference file for the kind of UI you are touching.

## Rule status: decided and default

Every reference file starts with a `Status:` line. **Decided** (with a date) means the rule was agreed with the product owner, and Claude follows it exactly. **Default** means it is the standard Datamize answer but has not been reviewed against a specific app. Claude uses a default only when the app has no pattern of its own, keeps the app's existing pattern otherwise, and tells you whenever it used a default so you can promote it to decided.

## Enforcement scripts

Both scripts live in `scripts/`. Run them from the app's root, not from the kit.

**`audit-ui.sh`** is a static grep check over source files. It flags hardcoded colours, arbitrary pixel values, `dark:` classes in apps without dark mode, `<div onClick>`, positive `tabIndex`, `user-scalable=no`, raw HTML form elements, placeholder used as label, and icon buttons with no `aria-label`. It exits non-zero on failure. Add `--since=<git ref>` to check only the lines added since the branch left that ref, so an older app's existing problems don't fail new work. The kit's preflight runs it that way; nothing runs it on commit.

```bash
bash <kit>/skills/datamize-ui/scripts/audit-ui.sh src                 # the whole app
bash <kit>/skills/datamize-ui/scripts/audit-ui.sh src --since=main    # only what this branch adds
```

| Variable | Effect |
| --- | --- |
| `DATAMIZE_DARK_MODE=1` | Skip the `dark:` class check, for apps that have a dark theme |
| `DATAMIZE_STRICT_COMPONENTS=1` | Turn the raw HTML element warning into a failure |

**`a11y-audit.spec.ts`** is a Playwright and axe-core test. It runs a WCAG 2.2 AA scan at 1280px and 390px wide. It also checks for a skip link, a single `h1`, `<html lang>`, a `<main>` landmark, and visible keyboard focus. Run it before a pull request that changes screens. Playwright runs only tests inside the app, so copy the file to the app's `e2e/` folder first (setup: `datamize-testing`, "Browser tests"):

```bash
BASE_URL=http://localhost:5173 ROUTES=/,/settings APP_NAME=MyApp \
  npx playwright test e2e/a11y-audit.spec.ts
```

| Variable | Default | Meaning |
| --- | --- | --- |
| `BASE_URL` | `http://localhost:5173` | Where the running app is served |
| `APP_NAME` | none | Label used in the report |
| `ROUTES` | `/` | Comma-separated paths; list every distinct layout |

## File map

All paths are under `references/`.

| File | Covers |
| --- | --- |
| `controls/select.md` | Anything that picks from a list: dropdowns, filters, multi-select, chips, tiles, radio cards, pickers |
| `controls/data-table.md` | Tables of records: toolbar, paging, sorting, rows, phone layout, column picker, bulk actions |
| `controls/forms.md` | Labels, field spacing, errors, required markers, sections, responsive layout, submit actions |
| `states.md` | Hover, pressed, keyboard focus and disabled states |
| `buttons.md` | Height, variants, icon buttons, loading, footer order, delete confirms |
| `tokens.md` | Font sizes, weights, spacing, category and badge colours |
| `lists.md` | Non-table sections such as Today, waiting lists and feeds |
| `layout.md` | App shell, navigation, page header, content width, grid, detail pages |
| `feedback.md` | Loading, skeletons, empty and error states, toasts, alerts |
| `overlays.md` | Dialogs, sheets, popovers, tooltips, menus |
| `foundations.md` | Colour roles, radius, shadows, motion, z-index, breakpoints, icons, dark mode |
| `content.md` | Wording, capitalisation, error text, dates, money, numbers, plurals, RTL |
| `accessibility.md` | Accessibility checks and what the component library does not do for you |
| `review.md` | Reviewing a screen and finishing UI work before a PR |

## Add a new rule

Do not invent one. When a case is not covered, Claude stops and asks you. Do not copy a pattern from another app, and do not add an option that lets each screen decide. Once you answer, the answer goes into the reference file and section it fits (Claude will say which), with a `decided` status and the date. If you are adding a rule by hand, do the same: pick the file from the table above, and keep the rule in one place.
