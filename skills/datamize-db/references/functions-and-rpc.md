# Database functions and RPCs

Examples use a neutral app: users belong to organisations (`org_id`), tasks belong to an organisation, and `private.can_edit_org(org_id)` is that app's helper. Use your app's own tables and helpers.

## Contents

- When to use an RPC
- How to write one
- Safe checks and writes
- Error codes
- Triggers
- Before finishing

## When to use an RPC

Use a database function called with `supabase.rpc(...)` when:

- One user action writes to **more than one table** (signing up creates an organisation, a member and a settings row). The function runs as one transaction: all rows are saved or none are.
- The write must follow a rule the client cannot be trusted with (limits, status changes, who may approve).
- A screen needs data shaped from several tables in one round trip (one function returning one `jsonb`).

Use plain `.from(table).insert/update/select` for a single-table change that RLS alone fully protects.

Never chain several client calls to do one multi-table write: if the second call fails, the first is already saved.

## How to write one

```sql
create or replace function public.complete_task(target uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  uid uuid := private.require_user();      -- 1. who is calling (raises if signed out)
  task record;
begin
  select t.id, t.org_id, t.status into task  -- 2. find the row
  from public.tasks t
  where t.id = target and t.deleted_at is null;

  if not found or not private.can_edit_org(task.org_id) then   -- 3. may they touch this row?
    raise exception 'not allowed' using errcode = '42501';
  end if;

  if task.status = 'done' then               -- 4. a repeat does nothing
    return;
  end if;

  update public.tasks set status = 'done' where id = target;   -- 5. the writes, in this one transaction
end;
$$;

revoke all on function public.complete_task(uuid) from public, anon;
grant execute on function public.complete_task(uuid) to authenticated, service_role;
```

Rules:

1. **Callable RPCs live in `public`**; helpers that only policies and other functions use live in `private` (see `rls-patterns.md`).
2. **`security definer` is the house default** for RPCs, because they write across tables whose RLS would otherwise block the steps. A definer function skips RLS, so it must do the checking itself:
   - First line: `private.require_user()` (from `assets/foundation.sql`).
   - Then an explicit permission check for the row(s) it touches; on failure `raise exception 'not allowed' using errcode = '42501'`.
   - Never trust an id the caller passes in as proof of ownership. Look it up against the caller.
3. Use `security invoker` instead when the function only reads or writes what the caller's own RLS already allows. RLS then does the checking.
4. Every function: `set search_path = ''` and schema-qualified names (`public.tasks`).
5. Mark read-only functions `stable`. Leave writing functions `volatile` (the default).
6. **Grants on every function, in the same migration:** `revoke all ... from public, anon;` then `grant execute ... to authenticated, service_role;`. Postgres grants execute to everyone by default.
7. Validate arguments inside the function (required fields, allowed values, `jsonb` shape) even when the client already validated. The function is also reachable directly through the API.
8. Raise errors with a short, user-safe message and an error code. No table names, SQL or ids of other people's rows in the message.
9. Pass structured input as typed arguments; use `jsonb` only for repeating groups (a list of members, a list of line items) and check its shape.
10. Return what the screen needs (the new id, or one `jsonb`), not whole rows from other users.
11. **"Delete" is an update:** set `deleted_at = now()` (soft delete, see `standard-columns.md`), never `delete from`.

## Safe checks and writes

- **Same answer for "not found" and "not yours".** Look the row up, then raise the same `'not allowed'` / `42501` whether it is missing or belongs to someone else, so a caller cannot find out which ids exist.
- **No row locks by default.** Read the row, check it, change it. Two people changing the same record in the same instant is rare in an internal tool, and a person can put it right. Use `select ... for update` only when a clash can't be put right afterwards (money, a limited number of places) and the spec says so.
- **Warn about conflicts, don't block them.** For an overlapping booking or a double-assigned person, return or show the clash and let staff save anyway. No exclusion constraints or blocking triggers unless the spec asks for them.
- **Repeating a call is harmless.** If the row is already in the state the call asks for (already done, already approved), return quietly instead of raising an error. A double tap or a retry after a timeout then does no harm.
- **Status changes go through the table's status trigger** (see `status-history.md`). The RPC only updates `status`; it never writes the history row itself.
- **Don't reveal what other accounts hold.** An error such as "this phone number is already registered" tells a stranger which numbers are in the app. Check only within the caller's own organisation or account, or give a neutral message.
- **No duplicates from a repeat.** An RPC that creates a row needs a unique constraint on what makes it the same record, so a double tap or a retry cannot add the same record twice.
- **No silent status resets.** An upsert (`on conflict ... do update`) or update must not overwrite a status that someone else set, especially an admin's decision (`cancelled`, `rejected`, `closed`). Write only the change the function is meant to make, and check the current status first. Reopening a closed row is a separate, explicit action for the role allowed to do it.
- **No stub checks.** A function or trigger that only `return new` or does nothing looks like protection but enforces nothing. Remove it, or keep it only when the app's `docs/DESIGN_DECISIONS.md` says the check was dropped on purpose, and say so in a comment.
- **Keep the API small.** Every function in `public` is reachable through the API. Remove RPCs the app no longer calls, in a migration.

## Error codes

Use only these codes, so the app can handle errors the same way everywhere:

| Code | When | Example message |
|---|---|---|
| `42501` | Signed out, not allowed, or the row does not exist for this caller | `not allowed` |
| `22023` | A missing or invalid argument | `Choose a task` |
| `P0001` (plain `raise exception` with no code) | A business rule says no | `This task is already closed.` |

Do not borrow other Postgres codes such as `23514`: Postgres itself uses that one for check constraints, so the app cannot tell the two apart.

## Triggers

- Trigger functions live in `private`, have `set search_path = ''`, and are never granted to `anon` or `authenticated`.
- A trigger function that reads or writes **another table** is `security definer`, so RLS on that table can't silently stop it. One that only checks or changes the new row (`new.x := ...`, or raises an error) can stay `security invoker`.
- A trigger enforces a rule that must hold no matter which path wrote the row. Business steps a user triggers belong in an RPC, not a trigger.

## Before finishing

- Regenerate the database types with the app's `gen:types` script, so calls to the RPC are typed.
- A pgTAP test (see `db-testing.md`) shows a signed-out caller and a caller without permission both get an error, and the allowed caller succeeds.
- `supabase db advisors` shows no function `search_path` warnings.
