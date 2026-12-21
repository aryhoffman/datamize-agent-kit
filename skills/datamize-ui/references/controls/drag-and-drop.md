# Drag and drop

Status: default (2026-12-21). No app currently uses drag-and-drop reordering. When one does, review against the actual implementation and promote to decided.

## When to use

- **Reordering a short list** (up to ~20 items) where order matters and the user sets it manually: agenda items, priority ranking, kanban columns, playlist.
- **Moving items between containers**: kanban lanes, assigning to groups.
- Do not use drag-and-drop as the only way to reorder — it is inaccessible on phones and difficult for keyboard and assistive-tech users. Always provide an alternative (see Accessibility below).

## Library

- Use `@dnd-kit/core` + `@dnd-kit/sortable` (React). Do not build from the HTML Drag and Drop API — it has poor mobile and accessibility support.
- Wrap the list in `<DndContext>` with `<SortableContext>`, and each item in `<useSortable>`.

## Visual design

### Drag handle

- Each draggable item shows a grip handle on the left: a 6-dot icon (`GripVertical` from Lucide, `h-4 w-4 text-muted-foreground`).
- The handle has `cursor-grab` (and `cursor-grabbing` while dragging).
- If the entire row is draggable, still show the handle so the affordance is visible.

### Dragging state

- The dragged item gets `opacity-50` at its original position (the placeholder).
- The drag overlay (the item under the cursor) gets `shadow-lg rounded-lg bg-card border ring-2 ring-primary/20` and is slightly scaled up (`scale-[1.02]`).
- Items in the list shift smoothly (`transition-transform duration-200`) to make room.

### Drop target

- When dragging over a valid drop zone, the zone shows `border-2 border-dashed border-primary bg-primary/5`.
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
- `dnd-kit` provides these announcements via its `announcements` prop — configure them, do not leave the defaults.

Additionally, provide a **"Move up / Move down"** context menu or button pair for each item, usable without entering drag mode. This covers users who cannot use drag at all.

## Phones

- Drag-and-drop works on touch but is clumsy in long lists. On screens below `md`, consider replacing drag handles with explicit "Move up" / "Move down" buttons, or a "Reorder" mode that shows arrow buttons on each item.
- Never auto-scroll faster than the user can follow.

## Performance

- Virtualise lists longer than 50 items (use `@tanstack/react-virtual` with `dnd-kit`).
- Keep the drag overlay lightweight — no heavy children or re-renders during the drag.
