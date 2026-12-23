# Page layout and navigation

Status: decided (2026-12-21) (2026-12-17). Sections inside a page (cards, rows) are decided in `lists.md` and `tokens.md`; this file covers the frame around them. If an app already has a shell, keep it and match these rules where they fill a gap.

## App shell

- **Desktop (`lg` and up):** a left sidebar (fixed width, about 16rem, collapsible to icons only if the app has many sections) and a content area. The sidebar holds the logo, the main sections, and the account menu at the bottom.
- **Phone and tablet (below `lg`):** a top bar with a menu button, the page title and the page's main action. The menu opens the same navigation in a sheet from the left. A bottom tab bar is used only for apps with 2 to 5 equal sections used all day, and then it replaces the sheet.
- One navigation, built once, used by both layouts. Items are not duplicated per screen size.
- The current section is marked in the sidebar (`accent` background, semibold, `aria-current="page"`). Navigation items are links, not buttons (`buttons.md`).
- A skip link ("Skip to content") is the first focusable element.
- Sections are named by what the user manages, in the user's words (not by table names).

## Page structure

Top to bottom, in this order:

1. **Page header:** page title (`tokens.md`), optional one-line description (muted), and the page's actions on the right. Breadcrumbs go above the title only on pages two or more levels deep.
2. **Toolbar** (if the page has a list or table): search, filters, settings (`controls/select.md`, `controls/data-table.md`).
3. **Content:** cards, a table, or a form.

- One page title per page, as the only `h1`. Section labels are `h2`, in order.
- Page actions: at most one `cta` button; the others are `outline` or `ghost`. On phones the main action stays in the header; the rest go into one `Actions` menu.
- Page title to first section: 32px (`tokens.md`).

## Width and grid

| Page type | Max content width |
|---|---|
| Forms, settings, detail text | at most 672px wide, left-aligned in the content area |
| Dashboards and card pages | at most 1152px wide |
| Data tables | full content width |

- Page padding: 16px on phones, 24px from `md`, 32px from `lg`.
- Card grids: 1 column on phones, 2 from `md`, 3 from `xl`, with the 32px section gap (`tokens.md`). A page with a side column keeps the side column at least 24rem (`lists.md`).
- Do not centre page content horizontally inside a wide area; align it to the start so the eye finds it in the same place on every page.

## Detail pages

- Header with the item's name as the title, its status badge next to it, and its actions on the right.
- Back link above the title, going to the list the user came from, with that list's filters kept.
- Content in cards; related lists (people, history) are separate cards under the main one.
- Edit in place on a form page or in a dialog or sheet (`overlays.md`); do not mix both in one app for the same kind of item.

## Page states

Every page has all four, in this order of checking: loading, error, empty, content. See `feedback.md`. A page never shows a blank area.

## Scrolling

- The page scrolls, not an inner box. The only inner scroll areas are tables (sticky header, `data-table.md`), long dropdown panels, and dialog bodies.
- Sticky: the app header on phones, and a table's toolbar and header. Do not make other things sticky; on a phone a sticky bar plus the keyboard hides the form.
- Long forms keep the submit area at the end of the form, not floating (`forms.md`).
