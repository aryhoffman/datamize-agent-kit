---
name: datamize-db
description: Datamize house database rules for Postgres and Supabase. Use for ANY database work, however small - creating or changing a table, column, index, policy, function, RPC, trigger, migration, seed data or a query that writes - in any Datamize app (Misameach, Tru-Optic and future apps). Apply the rules without being asked.
---

# Datamize database rules

Apply every rule below to all database work, every time, without asking. They are short on purpose; the file named after each rule has the detail and examples. Also follow Supabase's `supabase-postgres-best-practices` skill.

**Before you start:** read the app's `docs/DESIGN_DECISIONS.md` (or equivalent). An app can have an exception that Aryeh approved; the exception wins. If a rule here conflicts with the app's existing code, follow the rule for new work and tell the user about the old code. Don't rewrite old code unless asked.

## Tables (`standard-columns.md`, `lookup-tables.md`)

1. Every table has `id uuid primary key default gen_random_uuid()`, `created_at` and `updated_at` (`timestamptz not null default now()`). `updated_at` is kept by the shared `private.set_updated_at()` trigger.
2. **Soft delete on every table, no exceptions:** `deleted_at timestamptz` (null = live). "Delete" sets `deleted_at = now()`. Reads, policies and unique indexes ignore deleted rows.
3. **Dropdown values live in lookup tables**, one table per dropdown. Never an `enum`, never `CHECK (x in (...))`. `CHECK` is fine for ranges and lengths.
4. Names are lower-case `snake_case`. Use `text` (not `varchar`) and `timestamptz` (not `timestamp`).
5. Index every foreign key and every column a policy filters on.

## Security (`rls-patterns.md`)

6. Every new table: `enable row level security`, `revoke all ... from anon`, and one policy per operation (`select`, `insert`, `update`, `delete`), each with `to authenticated`. No `for all`.
7. Permission checks are helper functions in the `private` schema (`security definer`, `stable`, `set search_path = ''`). Call them as `(select private.is_staff())` inside policies, never bare. Never wrap in a column default.
8. Every `private` function revokes `execute` from `public` and `anon`. Only policy helpers are granted to `authenticated`.

## Functions and RPCs (`functions-and-rpc.md`, `status-history.md`)

9. One user action that writes more than one table is one RPC, never several client calls.
10. An RPC is `security definer` with `set search_path = ''`. It calls `private.require_user()` first, then checks the caller may touch **this row**; otherwise `raise exception 'not allowed' using errcode = '42501'`. `revoke ... from public, anon` and `grant execute ... to authenticated, service_role` in the same migration.
11. Error codes: `42501` not allowed, `22023` bad input, `P0001` business rule. Messages are short, safe to show a user, and never reveal other accounts' data.
12. Lock what you check (`select ... for update`). A repeat call does no harm and makes no duplicate. Never silently overwrite a status someone else set.
13. Status changes are recorded by the shared `private.log_status_change` trigger into `public.status_changes`. Add the trigger to every table with a `status` column.

## Migrations and tests (`seed-and-migrations.md`)

14. Every change is a migration. Lookup and other required rows are inserted by migrations, never `seed.sql`.
15. Every new table, policy and RPC gets a pgTAP test in `supabase/tests/`: the allowed user can, another user can't, a signed-out user can't.
16. Before finishing: `supabase db reset` runs clean, `supabase test db` passes, `supabase db advisors` shows no warnings, and the TypeScript types are regenerated.
