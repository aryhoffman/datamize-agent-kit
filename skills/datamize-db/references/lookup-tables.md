# Lookup Tables

Every dropdown or list of fixed values (statuses, roles, types, kinds, colours) is a lookup table.

- **No `enum` and no `CHECK (x in (...))`** for a list of values. Reference a lookup table with a foreign key instead.
- `CHECK` is still right for rules that are not a list: ranges, lengths, `end > start` (`check (quantity >= 0)`).

## One table per list (default)

Use one table per dropdown (`task_statuses`, `member_roles`, `project_types`). Each list then gets a real foreign key (a shared table can't stop a status column from holding a colour), its own extra columns (a project type has a default duration, a status doesn't) and its own permissions. Don't build one shared lookup table unless the user asks for it.

## Shape

Pick the key by how the value is used:

| Kind of list | Key | Column that uses it |
|---|---|---|
| Fixed values the code branches on (status, role, kind) | `code text primary key` | `status text not null references public.task_statuses (code)` |
| Lists admins add to and rename | `id uuid primary key default gen_random_uuid()` plus `code` or `name` unique | `project_type_id uuid references public.project_types (id)` |

With a `code` key the column still reads `'approved'`, queries need no join, and `status_changes` keeps storing readable codes.

Columns:

- `code` (or `key`): stable machine value, never shown, never renamed.
- `label`: the text users see.
- `sort_order int not null`, unique within the table (add a unique constraint): two rows with the same `sort_order` show in a random order.
- `deleted_at timestamptz`, like every table. Retire a value by setting `deleted_at`: dropdowns hide it, rows that already use it keep working.

## Data and changes

- Lookup rows are inserted by a migration, never by `seed.sql`: seed data never runs on staging or production (see `seed-and-migrations.md`).
- Change a label or `sort_order` with a migration, matched by `code`.
- RLS: everyone who uses the list can `select` it; only admins (or nobody, for code-driven lists) write.
- Index the foreign key column on the table that uses the list.
