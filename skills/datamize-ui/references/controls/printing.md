# Printing and PDF export

Status: default (2026-12-21). No app currently has print-specific styles or PDF export. When one does, review against the actual implementation and promote to decided.

## When to provide print support

- Any page the user might print or save as PDF: reports, schedules, event details, rosters, invoices, certificates.
- If the app has a "Print" or "Export PDF" button on a page, that page needs print styles.
- Do not add print styles to every page — only to pages with a clear print use case.

## Print stylesheet rules

Use `@media print` in a dedicated print stylesheet or Tailwind's `print:` variant.

### Hide on print

- App shell: sidebar, top bar, bottom tab bar, skip link.
- Interactive controls: buttons, filters, search bars, dropdowns, toggles.
- Toasts, tooltips, dialogs, and floating elements.
- "Print" and "Export" buttons themselves.
- Use `print:hidden` on these elements.

### Show on print

- Page title, content area, tables, and lists — full width.
- A header with the app logo (small, greyscale) and the page title, repeated on each printed page if possible (`position: running(header)` in paged media, or a simple top-of-page header).
- A footer with the print date and page number (`"Page " counter(page) " of " counter(pages)`).
- Use `print:block` for elements hidden on screen but needed on paper (e.g. a summary row, a full URL after a link).

### Typography and colour

- Body text: `text-black`, `bg-white`. Remove all background colours and decorative shadows.
- Links: show the URL after the link text in brackets using `a[href]::after { content: " (" attr(href) ")"; }` — only for external links. Internal app links hide the URL.
- Font size: `12pt` body, `14pt` headings. Use `pt` units, not `px` or `rem`, for print.
- Ensure sufficient contrast without relying on colour: use borders or patterns for chart data on print.

### Layout

- Remove `max-width` constraints — content fills the page width.
- Tables: add `border-collapse: collapse` and `1px solid #ccc` borders on all cells. Repeat `<thead>` on every page (most browsers do this automatically).
- Avoid page breaks inside a card, table row, or image: `break-inside: avoid`.
- Force page breaks before major sections if needed: `break-before: page`.
- Page margins: `@page { margin: 1.5cm; }`.

## Export PDF button

- Label: "Export PDF" or "Download PDF" (`outline` button variant, a download icon).
- Two approaches, simplest first:
  1. **`window.print()`** — opens the browser's print dialog with the print stylesheet applied. The user can save as PDF from the dialog. This is the default approach.
  2. **Server-side PDF generation** — use a headless browser (Puppeteer) or a PDF library (e.g. `@react-pdf/renderer`) on the server. Use this only when the PDF must look identical across browsers, include page numbers, or be generated without user interaction (e.g. emailed reports).
- Never use `html2canvas` + `jsPDF` to screenshot the page into a PDF — it produces blurry, inaccessible output.

## Accessibility of printed output

- Printed content should read in a logical order without the interactive elements.
- Data tables must have visible headers and borders on paper.
- Charts should have a data table alternative printed alongside or instead (see `charts.md`).
