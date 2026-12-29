# datamize-db changelog

## 2026-12-29

- `assets/foundation.sql`: revoke `anon` from the public-schema default privileges (tables, functions, sequences) and from all existing public objects, so new objects grant `anon` nothing by default. Closes the Supabase baseline footgun where each new table/function silently granted `anon`. A matching line added to `rls-patterns.md`.

## 2026-12-28

- Contents lists added to the reference files over 100 lines (`functions-and-rpc.md`, `safe-migrations.md`).

## 2026-12-24

- Rule 12 relaxed: conflicts are shown as warnings and left to people. No row locks, exclusion constraints, version columns or blocking triggers unless the spec asks for them. Repeat calls are still harmless, and access rules are unchanged.

## 2026-12-23

- The skill is app-neutral: no app names, examples use a neutral organisation app.
- `assets/foundation.sql` (new): the shared `private` schema, `require_user()`, `set_updated_at()`, `status_changes` and `log_status_change()`. Every app adds it once.
- `SKILL.md` is one page of 16 rules, applied to all database work without being asked. "Before you start" checks the foundation and the app's own permission helpers.
- Soft delete (`deleted_at`) on every table; an app skips it only with an exception recorded in its `docs/DESIGN_DECISIONS.md`.
- Lookup tables for dropdown values, one table per dropdown. No `enum`, no `CHECK (x in (...))`.
- `db-testing.md` (new): pgTAP layout, acting as a user, the test's own data, what to test for tables and RPCs.
- Trigger functions are `security definer` only when they read or write another table.
- Skill tests in `tests/`, runnable in any app.
- `db-testing.md`: a signed-out read raises `42501` (the table revokes `anon`); count rows only for signed-in roles. Soft-delete check skipped only with a recorded exception.

## 2026-12-22

- `rls-patterns.md` (new): RLS on every table, one policy per operation, `to authenticated`, helpers in `private`, the `(select ...)` wrap, grants on `private`.
- `functions-and-rpc.md` (new): when to use an RPC, how to write one, safe checks and writes, error codes, triggers.
- `status-history.md`: one shared `status_changes` table and trigger.
- 2026-12-23: Added `assets/schema-checks_test.sql` (bare helper calls in policies, CHECK lists, enums, tables without `deleted_at`, unindexed foreign keys; with exceptions and an allowance for old problems). Rule 16 and `db-testing.md` point to it. Added "Generated types" (`gen:types` script) to `seed-and-migrations.md`.
- 2026-12-23: Added `references/safe-migrations.md` (expand/contract, one transaction per file, lock timeout, go-ahead before destroying data, recipes for not-null, foreign keys, renames, drops, type changes, indexes, CHECK list or enum to lookup table, soft delete, turning on RLS). Rule 14 points to it. Recipes tested on Postgres 16.
- 2026-12-23: Schema checks: `pg_temp.exempt` accepts `'*'` for a decision covering a whole check (e.g. no soft delete in an app); `allowed` is for debt only and never goes up. Rule 14 now sends every change to an existing table to `safe-migrations.md`.
