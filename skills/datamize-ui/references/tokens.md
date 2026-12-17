# Type and spacing

Status: decided 2026-12-14, from a review of Misameach `/today`. The exact classes below are starting values; if an app already has a named token for the role, use it. Never add a size or weight outside this file.

## Type: five sizes

| Role | Use for | Starting classes |
| --- | --- | --- |
| Page title | One per page | `text-2xl font-bold` |
| Section label | Heading of a card or group | `text-xs font-semibold uppercase tracking-wide text-muted-foreground` |
| Row primary | Name or title in a list row, body text | `text-base font-semibold` (body: `font-normal`) |
| Row secondary | Detail line under a title | `text-sm text-muted-foreground` |
| Caption | Badges, hints, counts | `text-xs` |

- Three weights: regular (body), medium (controls: buttons, field labels, tabs), semibold (titles, row primary lines, section labels). Bold is for the page title and nothing else.
- Muted text never gets lighter than the app's `muted-foreground` token (it must stay at 4.5:1 on its background).
- Times and numbers that line up use `tabular-nums`.

## Section label

- One style everywhere, as in the table.
- It sits inside the top of its card, 12px above the content (see Sections in `lists.md`).

## Spacing (4/8 steps)

| Between | Space |
| --- | --- |
| Sections / cards | 32px (`gap-8`) |
| Card padding | 24px (`p-6`) |
| Rows in a list | 16px (`gap-4`) |
| Section label and its content | 12px (`mb-3`) |
| Label and its field | 8px |

- Page title to first section: 32px, the same as between sections.
- Use only these steps; no one-off pixel values.

## Category/badge colours

Status: decided 2026-12-16. A category chip (for example a family's association in Misameach) takes its colours from theme tokens, never hex values in a component.

- Five categories: `purple`, `green`, `yellow`, `blue`, `red`. Each has two tokens in the theme file: `--category-<name>` (background) and `--category-<name>-foreground` (text), with a light value in `:root` and a dark value in `.dark`.
- Map them in the Tailwind theme (`--color-category-<name>`) and use the classes `bg-category-<name> text-category-<name>-foreground`. Write the class names out in full so Tailwind finds them.
- A chip is a pale tint with darker text of the same hue (light) and a deep tint with pale text (dark). Every text/background pair is at least 4.5:1.
- A category with no colour (or no category) uses `bg-muted text-muted-foreground`.
- Misameach values:

| Name | Light bg / text | Dark bg / text |
|---|---|---|
| purple | `#ebe0fb` / `#5b3a99` | `#3a2a5c` / `#dccdf8` |
| green | `#d5efe1` / `#1e6b45` | `#1b4a33` / `#bde8d0` |
| yellow | `#fbeccb` / `#7a5600` | `#5a4208` / `#f6dfa0` |
| blue | `#d3e9fb` / `#1f5c8f` | `#1d3f60` / `#c0dff7` |
| red | `#f6d6da` / `#9b2335` | `#5e2530` / `#f6c6cd` |

Other apps keep the names and the pairing rule and change only the values.
- Dark values are needed only for an app with a dark theme. Misameach has none; leave out `.dark` values there. See `foundations.md` for how to add a dark theme.
- Other colour roles (success, warning, info, destructive, border) and radius, shadows, motion and icons are in `foundations.md`.
