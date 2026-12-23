# datamize-db changelog

## 2026-12-23

- `SKILL.md` is now one page of 16 rules applied to all database work, without being asked. The reference files hold the detail.
- Soft delete (`deleted_at`) on every table, no exceptions. An app skips it only where Aryeh says so in its `docs/DESIGN_DECISIONS.md`.
- Lookup tables for dropdown values, one table per dropdown. No `enum`, no `CHECK (x in (...))`. Retire a value with `deleted_at` (replaces `is_active`).
- Shared `private.set_updated_at()` trigger.
- Skill tests moved to `tests/`.

## 2026-12-22

- `rls-patterns.md` (new): RLS on every table, one policy per operation, `to authenticated`, helpers in `private`, `(select ...)` wrap (not in column defaults), grants on the `private` schema.
- `functions-and-rpc.md` (new): when to use an RPC, how to write one, safe checks and writes, error codes, triggers.
- `status-history.md`: rewritten to one shared `public.status_changes` table and `private.log_status_change` trigger.
