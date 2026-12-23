# Rich text editor

Status: default (2026-12-21). No app currently uses a rich text editor. When one does, review against the actual implementation and promote to decided.

## When to use

- Use a rich text editor when users need to format content with headings, bold, italic, links, and lists — typically for notes, descriptions, emails, or announcements.
- Do not use rich text for short single-line fields (name, title) or for data entry (numbers, dates). A plain `<textarea>` is enough for unformatted multi-line input.

## Library

- Use Tiptap (built on ProseMirror) or the editor already in the project. Do not add a second editor library.
- Wrap the editor in a reusable component (`<RichTextEditor>`) that accepts content (HTML or JSON), an `onChange` callback, and a `toolbar` config prop.

## Toolbar

- Place the toolbar above the editor area, inside the same card border.
- Default buttons, in this order: **Bold**, **Italic**, separator, **Heading 2**, **Heading 3**, separator, **Bullet list**, **Ordered list**, separator, **Link**, separator, **Undo**, **Redo**.
- Use icon buttons (`ghost` variant, 32 × 32px, icons from the app's set) with tooltips on hover.
- Active formatting state: the button gets the `accent` background (same as the sidebar's active state).
- Do not include: font family, font size, text colour, text alignment, images, tables, or code blocks unless the feature explicitly requires them. Start minimal — it is easier to add a button than to remove formatting users already relied on.

## Editor area

- Min height 120px. Max height 400px, then it scrolls.
- Styled with the app's body font at 14px, in a box with a 1px `border` (none on top, where the toolbar sits), rounded bottom corners and 12px padding.
- Placeholder text in `text-muted-foreground` when empty (e.g. "Write a note…").
- Focus ring (2px `ring`) on the entire editor container, not on individual paragraphs.

## Content model

- Store content as HTML (sanitised) or as the editor's JSON document format. Never store raw Markdown if the editor renders HTML — the round-trip loses formatting.
- **Sanitise on the server** before storing: allow only the tags the toolbar can produce (`p, h2, h3, strong, em, a, ul, ol, li, br`). Strip everything else.
- Links open in a new tab (`target="_blank" rel="noopener noreferrer"`).

## Read-only / display mode

- Render stored content with the same styles as the editor so formatting looks consistent.
- Style the rendered HTML with typography styles scoped to its container. Never let stored HTML leak into the page's global styles.

## Accessibility

- The editor area has `role="textbox"`, `aria-multiline="true"`, and `aria-label` matching the form field's label.
- Toolbar buttons have `aria-label` (e.g. "Bold") and `aria-pressed` for toggle states.
- All formatting is reachable via keyboard shortcuts: Ctrl/Cmd+B (bold), Ctrl/Cmd+I (italic), Ctrl/Cmd+K (link).
- The toolbar and editor are in the same tab order. Within the toolbar, arrow keys move between buttons (roving tabindex).

## Validation

- If the field is required, check that the content is not empty (strip tags and whitespace before checking — an empty `<p></p>` is empty).
- Max length, if enforced, counts plain-text characters, not HTML characters. Show a character counter below the editor in 12px `muted-foreground` text, switching to `destructive` near the limit.

## Phones

- The toolbar scrolls sideways on narrow screens instead of wrapping.
- The editor area takes at least half the visible viewport height so the user can see what they are typing above the keyboard.
