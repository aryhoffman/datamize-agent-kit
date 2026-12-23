# File upload

Status: default (2026-12-21). No app currently uses file upload. When one does, review against the actual implementation and promote to decided.

## Upload patterns

| Scenario | Pattern |
|---|---|
| A single file attached to a form field (profile photo, document) | Inline file input inside the form |
| Multiple files or images (gallery, attachments list) | Dropzone area with a file list below |
| A profile picture or avatar | Circular preview with an overlay change button |

## Inline file input

- A button labelled "Choose file" or "Upload" (`outline` variant, `buttons.md`) with an optional file-type hint below (12px `muted-foreground`, e.g. "PDF or image, up to 10 MB").
- After selection, show the file name and size next to the button, with a remove (×) button.
- Use a visually hidden `<input type="file">` triggered by the button — never the browser's default file input.
- Set `accept` to limit file types (e.g. `accept="image/*,.pdf"`).

## Dropzone

- A dashed-border area (2px dashed `border`, control radius, 32px padding, centred) with an upload icon and "Drag files here or click to browse".
- On drag-over: `primary` border and a `primary` 5% tint, with a "Drop to upload" label.
- After drop or selection, files appear in a list below the dropzone: file name, size, a progress bar during upload, and a remove button.
- Max file count and size: enforce on the client and show an inline error if exceeded. Never silently drop files.

## Avatar / photo upload

- Show the current image (or initials fallback) in a circle.
- On hover or focus, show a semi-transparent overlay with a camera icon and "Change photo".
- Clicking opens the file picker filtered to images.
- After selection, show a preview before saving. No cropping UI unless the app needs it — if it does, use a modal with a simple drag-to-reposition circle crop.
- Max file size: 5 MB. Accepted types: `image/jpeg, image/png, image/webp`.

## Upload behaviour

- **Client-side validation first:** check file type, size, and count before uploading. Show an inline error under the input.
- **Progress:** show a linear progress bar (4px high, `primary`, fully round) under each file during upload.
- **Success:** replace the progress bar with a check icon and the file name as a link (if the file is viewable).
- **Error:** replace the progress bar with an error message in 14px `destructive` text. Offer a retry button.
- **Cancel:** the user can cancel an in-progress upload. The file disappears from the list.
- Upload to a signed URL (Supabase Storage or equivalent) — never send the file through the app server as a base64 string in JSON.

## Accessibility

- The hidden `<input>` has an accessible label matching the visible button text.
- The dropzone has `role="button"`, `tabIndex={0}`, and responds to Enter and Space.
- File list items are in an `<ul>` with the file name, size, and status announced. The remove button has `aria-label="Remove [filename]"`.
- Progress is announced via `aria-live="polite"` or `role="progressbar"` with `aria-valuenow`.

## Security

- Never trust the client's file-type check alone — validate on the server.
- Uploaded files are served from a storage bucket with a separate domain or a `Content-Disposition: attachment` header, never from the app's own domain as inline HTML/JS.
- Strip EXIF metadata from images on the server before storing.
