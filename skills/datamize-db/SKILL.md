---
name: datamize-db
description: Datamize house database rules for Postgres and Supabase. Use for ANY database work, however small - creating or changing a table, column, index, policy, function, RPC, trigger, migration, seed data or a query that writes - in any Datamize app. Apply the rules without being asked.
---

# Datamize database rules

Apply every rule below to all database work, every time, without asking. They are short on purpose; the file named after each group has the detail and examples. Also follow Supabase's `supabase-postgres-best-practices` skill.

**Before you start:**
- Read the app's `docs/DESIGN_DECISIONS.md` (or equivalent). An exception recorded there wins over a rule here.
- Check that the app has the shared foundation (`private` schema, `private.require_user()`, `private.set_updated_at()`, `public.status_changes`, `private.log_status_change()`). If not, add `assets/foundation.sql` as a migration first.
- Check that the app has `supabase/tests/00_schema_checks_test.sql`. If not, copy `assets/schema-checks_test.sql` there (`db-testing.md`, "Schema checks").
- Find the app's own permission helpers (who is an admin, which organisation or group a user belongs to) and use them. If a helper you need doesn't exist, write it in `private` (`rls-patterns.md`).
- If the app's existing code breaks a rule, follow the rule for new work and tell the user about the old code. Don't rewrite old code unless asked.

## Tables (`standard-columns.md`, `lookup-tables.md`)

1. Every table has `id uuid primary key default gen_random_uuid()`, `created_at` and `updated_at` (`timestamptz not null default now()`), and a `private.set_updated_at()` trigger.
2. **Soft delete on every table:** `deleted_at timestamptz` (null = live). "Delete" sets `deleted_at = now()`. Reads, policies and unique indexes ignore deleted rows.
3. **Dropdown values live in lookup tables**, one table per dropdown. Never an `enum`, never `CHECK (x in (...))`. `CHECK` is fine for ranges and lengths.
4. Names are lower-case `snake_case`. Use `text` (not `varchar`) and `timestamptz` (not `timestamp`).
5. Index every foreign key and every column a policy filters on.

## Security (`rls-patterns.md`)

6. Every new table: `enable row level security`, `revoke all ... from anon`, and one policy per operation (`select`, `insert`, `update`, `delete`), each with `to authenticated`. No `for all`.
7. Permission checks are helper functions in the `private` schema (`security definer`, `stable`, `set search_path = ''`). Call them as `(select private.is_admin())` inside policies, never bare. Never wrap in a column default.
8. Every `private` function revokes `execute` from `public` and `anon`. Only policy and RPC helpers are granted to `authenticated`, by name.

## Functions and RPCs (`functions-and-rpc.md`, `status-history.md`)

9. One user action that writes more than one table is one RPC, never several client calls.
10. An RPC is `security definer` with `set search_path = ''`. It calls `private.require_user()` first, then checks the caller may touch **this row**; otherwise `raise exception 'not allowed' using errcode = '42501'`. `revoke ... from public, anon` and `grant execute ... to authenticated, service_role` in the same migration.
11. Error codes: `42501` not allowed, `22023` bad input, `P0001` business rule. Messages are short, safe to show a user, and never reveal other accounts' data.
12. **Keep conflict handling light.** Our apps are mostly internal tools: when two people's work clashes (overlapping bookings, both editing one record), show a warning and let them decide. Don't add row locks, exclusion constraints, version columns or blocking triggers unless the spec asks for them. A repeat call still does no harm and makes no duplicate, and an RPC checks the current status before changing it.
13. Every table with a `status` column gets a `private.log_status_change('<table>')` trigger, which records changes in `public.status_changes`.

## Migrations and tests (`seed-and-migrations.md`, `safe-migrations.md`, `db-testing.md`)

14. Every change is a migration. Lookup and other required rows are inserted by migrations, never `seed.sql`. Any migration that changes an existing table (even one with only demo data locally: it has real data in production) follows `safe-migrations.md`: expand then contract, no `begin`/`commit` in the file, `set lock_timeout`, constraints added `not valid` then validated, and the user's go-ahead before anything that destroys data.
15. Every new table, policy and RPC gets a pgTAP test in `supabase/tests/` (`db-testing.md`): the allowed user can, another user can't, a signed-out user can't. Create the test's own data; don't rely on `seed.sql`.
16. Before finishing: `supabase db reset` runs clean, `supabase test db` passes (including the schema checks), `supabase db advisors` shows no warnings, and the database types are regenerated with the app's `gen:types` script (`seed-and-migrations.md`, "Generated types").
