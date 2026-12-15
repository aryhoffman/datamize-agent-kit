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
