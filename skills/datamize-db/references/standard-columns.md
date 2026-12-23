# Standard columns

Every table has:

- `id uuid primary key default gen_random_uuid()` (or a natural key where noted, such as a lookup table's `code`).
- `created_at timestamptz not null default now()`.
- `updated_at timestamptz not null default now()`, kept current by the shared trigger below.
- `deleted_at timestamptz` (soft delete, below).

## Soft delete, on every table

- `deleted_at timestamptz`, null = live. This includes lookup tables, join tables and logs, so there is one rule to remember.
- "Delete" in the app sets `deleted_at = now()`. Never `delete from` in app code or RPCs.
- Reads and RLS `select` policies add `deleted_at is null` (admin screens may show deleted rows to restore them).
- Unique constraints become partial unique indexes: `create unique index ... where deleted_at is null`, so a deleted row doesn't block re-adding it.
- Foreign keys keep working: a soft-deleted parent still exists, so children are not orphaned. Hide them in reads instead of cascading.
- The only way to skip it: the app's `docs/DESIGN_DECISIONS.md` records an exception. Then don't add `deleted_at` there until that record changes.

## Actor columns

- `created_by`, `updated_by`: **not decided**. Ask the user before adding them. When added, write `default auth.uid()` (never `default (select auth.uid())`: Postgres rejects a subquery in a default).

## Shared `updated_at` trigger

`private.set_updated_at()` comes from `assets/foundation.sql`. Add one trigger per table, in the migration that creates it:

```sql
create trigger <table>_set_updated_at
  before update on public.<table>
  for each row execute function private.set_updated_at();
```

Do not write a per-table copy of the function.
