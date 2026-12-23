# Drag and drop

Status: default (2026-12-21). No app currently uses drag-and-drop reordering. When one does, review against the actual implementation and promote to decided.

## When to use

- **Reordering a short list** (up to ~20 items) where order matters and the user sets it manually: agenda items, priority ranking, kanban columns, playlist.
- **Moving items between containers**: kanban lanes, assigning to groups.
- Do not use drag-and-drop as the only way to reorder — it is inaccessible on phones and difficult for keyboard and assistive-tech users. Always provide an alternative (see Accessibility below).

## Library

- Use an established drag-and-drop library with keyboard and touch support. Do not build from the HTML Drag and Drop API — it has poor mobile and accessibility support.
- Wrap the list in `<DndContext>` with `<SortableContext>`, and each item in `<useSortable>`.

## Visual design

### Drag handle

- Each draggable item shows a grip handle on the left: a 6-dot grip icon (16px, `muted-foreground`).
- The handle shows the grab cursor (and the grabbing cursor while dragging).
- If the entire row is draggable, still show the handle so the affordance is visible.

### Dragging state

- The dragged item shows at 50% opacity in its original position (the placeholder).
- The drag overlay (the item under the cursor) is a `card` box with a 1px `border`, the control radius, shadow level 3 and a 2px ring in `primary` at 20%, scaled up to 102%.
- Items in the list slide over 200ms to make room.

### Drop target

- When dragging over a valid drop zone, the zone shows a 2px dashed `primary` border and a `primary` 5% tint.
- When dragging between containers (kanban), the target container highlights; individual items do not highlight.

## Interaction

- **Mouse:** press and drag the handle. A 5px movement threshold before dragging starts, to avoid accidental drags.
- **Touch:** long-press (200ms) on the handle to start dragging. Provide haptic feedback if the platform supports it.
- **Drop:** releasing the item commits the reorder immediately. No confirm step — the action is undoable.
- **Cancel:** pressing `Escape` while dragging cancels and returns the item to its original position.
- **Persist:** save the new order to the backend on drop. Show a toast on failure with a retry option.

## Accessibility (required alternative)

Every drag-and-drop list must also support keyboard reordering:

- The drag handle is focusable (`tabIndex={0}`, `role="button"`, `aria-label="Reorder [item name]"`).
- Pressing **Space** or **Enter** on the handle enters reorder mode. The screen reader announces "Picked up [item]. Use arrow keys to move, Space to drop, Escape to cancel."
- **Arrow Up / Down** (or Left / Right for horizontal lists) moves the item one position. Each move is announced: "[Item] is now at position 3 of 7."
- **Space** drops the item. Announced: "[Item] dropped at position 3 of 7."
- **Escape** cancels. Announced: "Reorder cancelled. [Item] returned to position 2."
- Configure the drag library's screen-reader announcements with these texts; don't leave its defaults.

Additionally, provide a **"Move up / Move down"** context menu or button pair for each item, usable without entering drag mode. This covers users who cannot use drag at all.

## Phones

- Drag-and-drop works on touch but is clumsy in long lists. On screens below `md`, consider replacing drag handles with explicit "Move up" / "Move down" buttons, or a "Reorder" mode that shows arrow buttons on each item.
- Never auto-scroll faster than the user can follow.

## Performance

- Virtualise lists longer than 50 items (render only the rows on screen), with a drag library that supports it.
- Keep the drag overlay lightweight — no heavy children or re-renders during the drag.
