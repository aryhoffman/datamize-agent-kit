# Charts and data visualisation

Status: default (2026-12-21). No app currently uses charts. When one does, review this file against the actual implementation and promote to decided.

## When to use a chart

- Use a chart when the user needs to spot a trend, compare magnitudes, or see a distribution — not to display a single number (use a stat card) or a short list (use a table).
- Every chart answers one question. State that question as the chart title.

## Library

- Use the charting library already in the project. Do not add a second one. A new app picks one and records it in its design decisions.
- Wrap each chart type in a reusable component (`<BarChart>`, `<LineChart>`) that accepts data and config props, not raw SVG or canvas.

## Chart types and when to pick them

| Data shape | Chart |
|---|---|
| Change over time (days, months, quarters) | Line chart |
| Comparing categories (rooms, teams, regions) | Horizontal bar chart |
| Part of a whole (budget split, status breakdown) | Stacked bar or 100% stacked bar — not a pie chart |
| Distribution (scores, ages) | Histogram (vertical bar, no gaps) |
| Two numeric variables | Scatter plot |
| A single KPI with context | Stat card: big number, label, trend arrow or sparkline |

- Avoid pie and donut charts — bar charts are easier to read when categories exceed 3.
- Avoid 3D effects, gradients on data marks, and dual Y-axes.

## Layout

- Chart container: a `card` box with a 1px `border`, the control radius and 16px padding, the same card styling as the rest of the app.
- Chart title: 14px medium, above the chart, left-aligned.
- Optional subtitle or date range: 12px `muted-foreground`, below the title.
- Min height: 200px; max height: 400px. Responsive: the chart fills its container width.
- On phones, horizontal bar charts are preferred over vertical because labels don't rotate.

## Colours

- Use theme tokens, never hardcoded hex. Series colours come from a defined palette of 6–8 distinguishable colours that meet 3:1 contrast against the card background.
- The first series uses `--primary`; subsequent series use `--chart-1` through `--chart-6` (define these in the theme).
- Never rely on colour alone to distinguish series — add labels, patterns, or direct annotation.

## Axes and labels

- Always label both axes with units. Use short labels; rotate only as a last resort.
- Y-axis: start at zero for bar charts. Line charts may start at a contextual minimum if the range is narrow and zero would flatten the data — note the non-zero start visually.
- Grid lines: horizontal only, in `muted` at 30%, no vertical grid.
- Format numbers with locale-aware separators (content.md). Abbreviate large numbers: 1.2K, 3.4M.

## Interactivity

- Tooltip on hover/focus: show the exact value, the series name, and the axis label. Style: `popover` background with `popover-foreground` text, a small radius, 1px `border`, shadow level 2, 14px text, 8px padding.
- Keyboard: the chart container is focusable (`tabIndex={0}`); arrow keys move between data points and read values via `aria-label` or a live region.
- A legend appears only when there are 2+ series. Place it below the chart, not to the side.

## Accessibility

- Every `<svg>` chart has `role="img"` and an `aria-label` that summarises the data (e.g. "Bar chart showing revenue by quarter, Q1 $12K, Q2 $18K…").
- Provide a "View as table" toggle that shows the same data in an accessible `<table>`. This is required for screen-reader users.
- Respect `prefers-reduced-motion`: disable animated transitions when it is set.
- Colour contrast of data marks against the background: at least 3:1 (WCAG 1.4.11 non-text contrast).

## Stat cards / KPI tiles

- Big number: 30px semibold. Label below: 14px `muted-foreground`.
- Trend indicator: a small arrow (▲ / ▼) with `text-green-600` or `text-red-600` and the percentage, e.g. "▲ 12% vs last month". Use semantic colour tokens if the app defines them.
- Optional sparkline beside or below the number: 60×20px, no axes, drawn in `primary`.
- Lay out stat cards in a row: two columns on phones, four from the `md` breakpoint, 16px apart.

## Dashboard pages

- Max width: 1152px (`layout.md`).
- Structure: stat cards at the top, then charts, then tables. Each section in its own card.
- A dashboard is not a landing page — it shows data the user checks daily. If the user does not check it daily, it is a report, not a dashboard.
