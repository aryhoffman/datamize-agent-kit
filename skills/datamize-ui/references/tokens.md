# Type and spacing

Status: decided 2026-12-14. Sizes are in px at the default 16px root. If an app already has a named token for a role, use it. Never add a size or weight outside this file. Class names for each stack: `stacks/`.

## Type: five sizes

| Role | Use for | Size / line height | Weight and colour |
| --- | --- | --- | --- |
| Page title | One per page | 24 / 32px | bold |
| Section label | Heading of a card or group | 12 / 16px, uppercase, slightly wider letter spacing | semibold, `muted-foreground` |
| Row primary | Name or title in a list row, body text | 16 / 24px | semibold (body text: regular) |
| Row secondary | Detail line under a title | 14 / 20px | regular, `muted-foreground` |
| Caption | Badges, hints, counts | 12 / 16px | semibold (badges), regular (hints, counts) |

- Three weights: regular (body), medium (controls: buttons, field labels, tabs), semibold (titles, row primary lines, section labels). Bold is for the page title and nothing else.
- Muted text never gets lighter than the app's `muted-foreground` token (it must stay at 4.5:1 on its background). On a tinted surface (`secondary`, `sidebar-accent`, hover, selected) use that surface's `-foreground` token instead.
- Times and numbers that line up use tabular (fixed-width) figures.

## Section label

- One style everywhere, as in the table.
- It sits inside the top of its card, 12px above the content (see Sections in `lists.md`).

## Spacing (4/8 steps)

| Between | Space |
| --- | --- |
| Sections / cards | 32px |
| Card padding | 24px |
| Rows in a list | 16px |
| Section label and its content | 12px |
| Label and its field | 8px |

- Page title to first section: 32px, the same as between sections.
- Use only these steps; no one-off pixel values.

## Category/badge colours

Status: decided 2026-12-16. A category chip (for example a record's category or tier) takes its colours from theme tokens, never hex values in a component.

- Five categories: `purple`, `green`, `yellow`, `blue`, `red`. Each has two tokens in the theme file: `--category-<name>` (background) and `--category-<name>-foreground` (text), with a light value in `:root` and a dark value in `.dark`.
- Components use the token pair for the category (background `category-<name>`, text `category-<name>-foreground`), never a colour value.
- A chip is a pale tint with darker text of the same hue (light) and a deep tint with pale text (dark). Every text/background pair is at least 4.5:1.
- A category with no colour (or no category) uses the `muted` background with `muted-foreground` text.
- Starting values (an app may change the values, never the names or the pairing rule):

| Name | Light bg / text | Dark bg / text |
|---|---|---|
| purple | `#ebe0fb` / `#5b3a99` | `#3a2a5c` / `#dccdf8` |
| green | `#d5efe1` / `#1e6b45` | `#1b4a33` / `#bde8d0` |
| yellow | `#fbeccb` / `#7a5600` | `#5a4208` / `#f6dfa0` |
| blue | `#d3e9fb` / `#1f5c8f` | `#1d3f60` / `#c0dff7` |
| red | `#f6d6da` / `#9b2335` | `#5e2530` / `#f6c6cd` |

- Dark values are needed only for an app with a dark theme. In an app without a dark theme, leave out the `.dark` values. See `foundations.md` for how to add a dark theme.
- Other colour roles (success, warning, info, destructive, border) and radius, shadows, motion and icons are in `foundations.md`.
