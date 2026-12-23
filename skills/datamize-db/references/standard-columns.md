# Standard Columns

- Primary key: `id` (`uuid` default `gen_random_uuid()`, or domain-appropriate key where specified).
- Timestamps: `created_at` (`timestamptz not null default now()`) and `updated_at` (`timestamptz not null default now()`), kept current by the shared trigger below.
- **Soft delete on every table, no exceptions** (Aryeh, 2026-12-23): `deleted_at timestamptz` (null = live). This includes lookup tables, join tables and logs, so there is one rule to remember.
  - "Delete" in the app sets `deleted_at = now()`. Never `delete from` in app code or RPCs.
  - Reads and RLS `select` policies add `deleted_at is null` (staff screens may show deleted rows to restore them).
  - Unique constraints become partial unique indexes: `create unique index ... where deleted_at is null`, so a deleted row doesn't block re-adding it.
  - Foreign keys keep working: a soft-deleted parent still exists, so children are not orphaned. Hide them in reads instead of cascading.
  - The only way to skip it: Aryeh says so for an app, and the app's `docs/DESIGN_DECISIONS.md` records it. Then don't add `deleted_at` there until that record changes.
- Actor columns `created_by`, `updated_by`: **not decided**. Ask the user before adding them. When added, write `default auth.uid()` (never `default (select auth.uid())`: Postgres rejects a subquery in a default).

## Shared `updated_at` trigger

Status: default (2026-12-22). Misameach has none yet, so each table writes its own or `updated_at` goes stale.

One function per app, one trigger per table that has `updated_at`:

```sql
create function private.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger <table>_set_updated_at
  before update on public.<table>
  for each row execute function private.set_updated_at();
```

- Add the trigger in the same migration that creates the table.
- No grant to `authenticated` or `anon` (see "Grants on the `private` schema" in `rls-patterns.md`).
- Do not write a per-table copy of this function.
