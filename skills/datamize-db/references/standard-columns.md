# Standard Columns

- Primary key: `id` (`uuid` default `gen_random_uuid()`, or domain-appropriate key where specified).
- Timestamps: `created_at` (`timestamptz not null default now()`) and `updated_at` (`timestamptz not null default now()`), kept current by the shared trigger below.
- Soft delete (`deleted_at`, `archived_at`, `is_active` on a domain table): **not decided** (open question for Aryeh, 2026-12-22). Misameach uses none; it retires rows through `status`. Do not add one on your own: ask the user. (`is_active` on lookup tables is decided, see `lookup-tables.md`.)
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
