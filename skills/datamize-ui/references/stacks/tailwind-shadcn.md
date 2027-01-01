# Stack: Tailwind CSS + shadcn/ui

Use this file only when the app is styled with Tailwind CSS and uses shadcn/ui components (on Radix or Base UI). The rules live in the other reference files as design values; this file says how to write them in this stack. Another stack gets its own file in `stacks/`.

Tailwind's spacing unit is 4px (`h-9` = 36px, `p-6` = 24px). Theme tokens are CSS variables in the theme file, mapped in the Tailwind theme, so `primary` is `bg-primary` / `text-primary` / `border-primary`, and "`primary` at 30%" is `border-primary/30`.

## Contents

- Type and spacing (`tokens.md`)
- States (`states.md`)
- Foundations (`foundations.md`)
- Buttons (`buttons.md`)
- Layout, lists, navigation, overlays
- Forms (`controls/forms.md`)
- Date and time (`controls/date-time.md`)
- Select, pickers and chips (`controls/select.md`)
- Tables (`controls/data-table.md`)
- Charts (`controls/charts.md`)
- Rich text (`controls/rich-text.md`)
- Drag and drop (`controls/drag-and-drop.md`)
- File upload (`controls/file-upload.md`)
- Printing (`controls/printing.md`)
- Other

## Type and spacing (`tokens.md`)

| Rule | Classes |
| --- | --- |
| Page title 24/32 bold | `text-2xl font-bold` |
| Section label 12/16 semibold uppercase, muted | `text-xs font-semibold uppercase tracking-wide text-muted-foreground` |
| Row primary 16/24 semibold (body regular) | `text-base font-semibold` (body `font-normal`) |
| Row secondary 14/20 muted | `text-sm text-muted-foreground` |
| Caption 12/16 | `text-xs` |
| Weights regular / medium / semibold / bold | `font-normal` / `font-medium` / `font-semibold` / `font-bold` |
| Tabular figures | `tabular-nums` |
| 32 / 24 / 16 / 12 / 8px spacing | `gap-8` / `p-6` / `gap-4` / `mb-3` / `gap-2` |

Category chips: map `--category-<name>` and `--category-<name>-foreground` in the Tailwind theme (`--color-category-<name>`) and use `bg-category-<name> text-category-<name>-foreground`. Write the class names out in full so Tailwind finds them. No category: `bg-muted text-muted-foreground`.

## States (`states.md`)

| Rule | Classes |
| --- | --- |
| Filled hover | `hover:bg-primary/90`, `hover:bg-destructive/90` |
| Tinted hover | `bg-destructive/10` → `hover:bg-destructive/20` |
| Outline, ghost, pills, rows, unpicked chips hover | `hover:bg-accent hover:text-accent-foreground`, outlined: `hover:border-primary/30` |
| Table rows, calendar cells hover | `hover:bg-accent/60` |
| Field box hover | `hover:border-primary/30` |
| Colour fade 150ms | `transition-colors duration-150` |
| Pressed | `active:scale-[0.98]` |
| Disabled | `disabled:opacity-50 disabled:pointer-events-none` |
| Focus, buttons and rows | `focus-visible:ring-2 focus-visible:ring-ring focus-visible:ring-offset-2` |
| Focus, field boxes | `focus-visible:border-primary/50 focus-visible:ring-2 focus-visible:ring-primary/40` |
| Touch sizes (decide by pointer, not width) | `pointer-coarse:` prefix, e.g. `h-9 pointer-coarse:h-11` |

## Foundations (`foundations.md`)

| Rule | Classes |
| --- | --- |
| Control radius / card radius / fully round | `rounded-lg` / `rounded-xl` / `rounded-full` |
| Shadow 1 / 2 / 3 | `shadow-sm` / `shadow-md` / `shadow-lg` |
| Icons 16 / 20 / 32–40px | `size-4` / `size-5` / `size-8` to `size-10` (`lucide-react`) |
| Dark theme | token values under `.dark`; no `dark:` classes in an app without a dark theme |

## Buttons (`buttons.md`)

- The Button component is shadcn's `src/components/ui/button.tsx`. Links render through it with `asChild` (Radix) or `render` (Base UI), or use `buttonVariants`.
- Layout-only classes allowed on a Button: `w-full`, `flex-1`, `w-fit`, `self-start`, `mr-auto`.
- Sizes: `default` = `h-9 px-3 pointer-coarse:h-11`; `icon` = `size-9 pointer-coarse:size-11`. Delete any `sm`, `lg`, `xs` sizes and per-button `h-*` / `min-h-*` overrides.
- Base: `rounded-lg text-sm font-medium gap-1.5`, icons `size-4`.
- `link` variant: `h-auto p-0`, font size inherited.
- `destructive`: `bg-destructive text-destructive-foreground`. `destructive-soft`: `bg-destructive/10 text-destructive hover:bg-destructive/20`. Both `focus-visible:ring-ring`.
- Icon buttons: `size="icon"`, `variant="ghost"` (or `outline`), with `Tooltip`.
- Loading: `Loader2` from lucide with `animate-spin size-4`; keep width with `min-w-*`. Remove app-specific `Spinner` wrappers or make them render `Loader2`.
- Footer: `flex justify-end gap-2`; dialogs on phones `flex-col-reverse sm:flex-row`; a left trigger `sm:mr-auto`.
- Permanent delete: `AlertDialog`.

## Layout, lists, navigation, overlays

| Rule | Classes |
| --- | --- |
| Content width 672 / 1152px | `max-w-2xl` / `max-w-6xl` |
| Current nav item | `bg-accent font-semibold` + `aria-current="page"` |
| Nav icon 16px / bottom-tab icon 20px | `size-4` / `size-5` |
| Nav count badge 12px medium pill | `text-xs font-medium rounded-full` |
| Breadcrumb 14px muted | `text-sm text-muted-foreground` |
| Bottom tab bar safe area, above content | `pb-[max(0.375rem,env(safe-area-inset-bottom))] z-50 border-t bg-background` |
| Collapsed sidebar 56px | `w-14` |
| Times don't wrap | `whitespace-nowrap` |
| Dialog 448 / 512px, phone margin | `max-w-md` / `max-w-lg`, `w-[calc(100%-2rem)]` |
| Mixed dialog footer | `flex justify-between` |
| Right sheet 448 / 576px | `w-full sm:max-w-md` / `sm:max-w-xl` |
| Bottom sheet top corners | `rounded-t-xl` |
| Popover max 320px | `w-80` |
| Dim background (not stock `bg-black/10` + blur) | overlay `bg-black/50`, no `backdrop-blur-*` |
| Keep the corner Close X | don't hide it with `[&>button]:hidden`; pass `showCloseButton` where shadcn gates it |
| Accessible components | shadcn on Radix or Base UI |

Stock shadcn ships a faint `bg-black/10` overlay, sometimes with `backdrop-blur-sm`; replace it with `bg-black/50` and no blur (`overlays.md`). Discard guard: give the shared `Dialog` / `Sheet` wrapper a `dirty` boolean and an `onDiscard` callback, and on an implicit close (backdrop or `Escape`) show the confirm instead of closing when `dirty` is set. Wire each form's "has the user changed anything" into `dirty` — don't re-implement the guard per form.

## Forms (`controls/forms.md`)

| Rule | Classes / components |
| --- | --- |
| Input and select trigger 36 / 44px | `h-9 pointer-coarse:h-11` |
| Textarea at least 96px | `min-h-24` |
| Label 14px medium | `text-sm font-medium` |
| Label to field 8px | shadcn `Field` (vertical) |
| Between fields 20 / 16px | `gap-5` in `FieldGroup` / `gap-4` |
| Between sections 32px | `gap-8`, or `Separator` |
| Two columns 12px apart, one on phones | `grid grid-cols-1 sm:grid-cols-2 gap-3` |
| Fieldset and legend | `FieldSet` / `FieldLegend`; legend `text-base font-medium` |
| Inline error 14px destructive | `FieldError` (`text-sm text-destructive`) |
| Invalid field | `aria-invalid="true"` + `border-destructive ring-destructive/20` |
| Description line | `FieldDescription` |
| Row aligned to top | `items-start` |
| Chips 36 / 44px, pill | `h-9 pointer-coarse:h-11 rounded-full` |
| Legend above chips 8px | `mb-2` |
| Choice tiles at least 56px | `min-h-14` |
| Form in a card, max 512px centred | `max-w-lg mx-auto` |
| Section inner gap 12px | `gap-3` |

## Date and time (`controls/date-time.md`)

| Rule | Classes / components |
| --- | --- |
| Native date / time input in a labelled field | `<Input type="date">` / `type="time"` inside `Field` + `FieldLabel` |
| Date 160px / time 128px | `w-40 max-w-full` / `w-32 max-w-full` |
| Start/end pair, 12px apart, max 320px | `grid max-w-xs grid-cols-2 gap-3` |
| Inline error | `text-sm text-destructive` + `role="alert"` |
| Conflict note | `rounded-lg bg-muted px-3 py-2 text-sm` + `role="status"` |
| Custom calendar | shadcn `Calendar` (`react-day-picker`) |
| Calendar header cell | `py-2 px-3 text-sm font-medium text-muted-foreground text-center bg-muted/50` |
| Today column / label / circle | `bg-primary/5` / `font-semibold text-primary` / `size-7 rounded-full bg-primary text-primary-foreground inline-flex items-center justify-center` |
| Time gutter labels | `align-top pt-1 pr-3 text-right text-xs text-muted-foreground` |
| Grid lines | `border-b` (header), `border-t border-border` (hour), `border-t border-border/50` (half hour) |
| Event block | `px-2 py-1 rounded-md text-xs truncate` + `bg-category-<name> text-category-<name>-foreground` |

## Select, pickers and chips (`controls/select.md`)

- Every dropdown is the app's one list picker (`Popover` + search input + listbox). Don't use shadcn `Select` or `NativeSelect` to choose values.
- Chips: `rounded-full h-9 pointer-coarse:h-11 font-medium`, in a wrapping `flex flex-wrap` row, on a toggle group (`aria-pressed`).
- Triggers and panel buttons `h-9 pointer-coarse:h-11`; list rows `h-8 pointer-coarse:h-11`.
- **Base UI:** its `data-selected` attribute has no value, so a `data-[selected]:` style doesn't match. Style the picked row with `aria-selected:` instead.

## Tables (`controls/data-table.md`)

| Rule | Classes |
| --- | --- |
| Header background / cell hover | `bg-muted` / `hover:bg-muted/50` on the cell |
| Cell padding 8 × 12px, header 40px | `px-2 py-3`, header `h-10` |
| Zebra stripes | `even:bg-muted/30` |
| Selected phone card | `border-primary/50 bg-primary/5` |

## Charts (`controls/charts.md`)

| Rule | Classes |
| --- | --- |
| Container | `rounded-lg border bg-card p-4` |
| Title / subtitle | `text-sm font-medium` / `text-xs text-muted-foreground` |
| Grid lines | `stroke-muted/30` |
| Tooltip | `bg-popover text-popover-foreground rounded-md border shadow-md text-sm p-2` |
| Stat number / label | `text-3xl font-semibold` / `text-sm text-muted-foreground` |
| Sparkline | `stroke-primary` |
| Stat cards row | `grid grid-cols-2 md:grid-cols-4 gap-4` |

## Rich text (`controls/rich-text.md`)

| Rule | Classes |
| --- | --- |
| Toolbar buttons 32px | `variant="ghost"` `size-8` |
| Active format | `bg-accent` |
| Height 120–400px, scrolls | `min-h-[120px] max-h-[400px] overflow-y-auto` |
| Editor box | `text-sm rounded-b-lg border border-t-0 p-3` |
| Focus | `focus-within:ring-2 focus-within:ring-ring` on the container |
| Counter | `text-xs text-muted-foreground`, near the limit `text-destructive` |
| Toolbar scrolls sideways | `overflow-x-auto flex-nowrap` |

## Drag and drop (`controls/drag-and-drop.md`)

| Rule | Classes / libraries |
| --- | --- |
| Grip | `GripVertical` (lucide) `size-4 text-muted-foreground` |
| Cursors | `cursor-grab`, while dragging `cursor-grabbing` |
| Placeholder | `opacity-50` |
| Drag overlay | `shadow-lg rounded-lg bg-card border ring-2 ring-primary/20 scale-[1.02]` |
| Items slide 200ms | `transition-transform duration-200` |
| Drop zone | `border-2 border-dashed border-primary bg-primary/5` |
| Long lists | `dnd-kit` with `@tanstack/react-virtual` |

## File upload (`controls/file-upload.md`)

| Rule | Classes |
| --- | --- |
| Hint | `text-xs text-muted-foreground` |
| Drop area / drag-over | `border-2 border-dashed rounded-lg p-8 text-center` / `border-primary bg-primary/5` |
| Progress bar | `h-1 bg-primary rounded-full` |
| Error | `text-sm text-destructive` |

## Printing (`controls/printing.md`)

`print:hidden`, `print:block`, `print:text-black print:bg-white`. Server-side PDFs: Puppeteer, or `@react-pdf/renderer` in a React app.

## Other

| Rule | Classes / libraries |
| --- | --- |
| Breakpoints `sm` / `md` / `lg` / `xl` | Tailwind defaults (640 / 768 / 1024 / 1280px) |
| Tabular figures | `tabular-nums` |
| Disabled field | `disabled:opacity-50 disabled:cursor-not-allowed disabled:pointer-events-none` |
| Reloading content dimmed | `opacity-60` |
| Dialog max 85% height, only the body scrolls | dialog `flex max-h-[85dvh] flex-col overflow-hidden`; body `min-h-0 flex-1 overflow-y-auto` with the side padding on the body itself |
| Rendered rich text | `prose` (Tailwind Typography), scoped to the container |
| Charts in a React app | Recharts |
| Drag and drop in a React app | `@dnd-kit/core` + `@dnd-kit/sortable` |
| Icon set | Lucide (`lucide-react`) |
| Drag announcements | `dnd-kit`'s `announcements` prop |
