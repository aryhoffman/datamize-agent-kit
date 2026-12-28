# Navigation

Status: decided (2026-12-21). Supplements `layout.md` (which defines the app shell, page header, and scroll rules). This file covers sidebar items, grouping, badges, breadcrumbs, mobile bottom nav, and active-state logic.

## Sidebar items

- Each item has: an icon (16px, from the app's icon set), a label, and a route.
- Items are grouped under plain-text group labels (e.g. "Work", "Setup"). Groups appear in the sidebar with a small label and a visual separator.
- Items are ordered by task frequency, not by table name. The most-used items sit at the top.
- Admin-only or role-gated items appear only when the user has that role. Never show a greyed-out item the user cannot reach.
- Items that are reached only from a button on another page (e.g. "New event") are not in the sidebar.

## Active state

- The current item gets the `accent` background, semibold text, and `aria-current="page"`.
- Match on prefix: `/customers` is active when the path is `/customers`, `/customers/123`, or `/customers/123/edit`. Match the longest prefix when routes overlap.
- On phones with a bottom tab bar, the active tab gets `text-primary`; inactive tabs get `text-muted-foreground`.

## Badges and counts

- A badge on a nav item shows a count of things that need attention (pending approvals, unread messages). Use 12px medium text in a fully rounded pill beside the label.
- Counts are live: fetch on mount and on route change, or subscribe. Never show a stale count.
- When the sidebar is collapsed to icons only, show the count as a small dot or mini-badge on the icon.
- Zero means no badge — do not show "0".
- **After a mutation on the current page** (approve, delete, create), update the count in the sidebar immediately — do not wait for a route change or a full refetch. A count that stays at "5" after the user just approved one of the five feels broken.

## Breadcrumbs

- Show breadcrumbs only on pages two or more levels deep (a detail page, an edit page inside a detail page).
- Place them above the page title, in 14px `muted-foreground` text.
- Format: `Section / Item name` with links back to each level. The current page is plain text (not a link).
- Use the component library's Breadcrumb component, not a hand-built `<nav>`.
- On phones, replace the full breadcrumb trail with a single back link: `← Section` (the parent page's name).

## Back links on detail pages

- A detail page (customer, order, product) shows a back link above the title that returns to the list the user came from, preserving filters and scroll position.
- Use `router.back()` or the referrer path, not a hardcoded route, so filters are kept.
- Label: `← Customers`, not `← Back` (name the destination).

## Mobile bottom tab bar

- Use only when the app has 2–5 equally important sections used throughout the day.
- Each tab: icon (20px) above label (12px medium), centred in a tappable area at least 48×48px.
- The bar sits at the bottom, keeps clear of the device's safe area (bottom padding of at least 6px or the safe-area inset, whichever is larger), stays above page content, and has a top border and the `background` colour.
- The bottom bar shows only the most essential items — settings, secondary pages, and admin tools go in the sidebar/sheet, not in the bar.
- Do not combine a bottom tab bar with a hamburger sheet for the same items. The bar replaces the sheet for those items.

## Collapsible sidebar

- The sidebar collapses to icon-only width (56px) on user toggle.
- On first login (per session), start expanded; auto-collapse after the first navigation to save space.
- The toggle button uses `PanelLeftClose` / `PanelLeftOpen` icons.
- The logo switches between full and icon-only variants.
- Tooltips appear on icon-only items on hover (after 300ms, per `overlays.md`).

## Account menu

- Sits at the bottom of the sidebar: avatar with initials, user name, and a dropdown with account actions (settings, sign out).
- Use a `DropdownMenu` from the component library.
- On phones, the account menu is in the sidebar sheet or the settings page — not in the bottom bar.
