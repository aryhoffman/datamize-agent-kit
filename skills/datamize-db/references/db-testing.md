# Database tests (pgTAP)

Every new table, policy and RPC gets a test. Tests prove who **can** and who **can't**, because a security rule that is never tested is never known to work.

## Where and how they run

- One file per area: `supabase/tests/<area>_test.sql` (for example `org_access_test.sql`). Add to the area's file; start a new file for a new area.
- Run all of them with `supabase test db`. It must pass before a task is done.
- Each file runs inside a transaction and rolls back, so tests never change the database:

```sql
begin;
create extension if not exists pgtap with schema extensions;
set search_path = extensions, public, pg_temp;

select plan(6);   -- the number of checks below; update it when you add one

-- Act as a user: set who they are, then switch to their role.
create function pg_temp.act_as(uid uuid) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object('sub', uid, 'role', 'authenticated')::text, true);
$$;
create function pg_temp.act_as_anon() returns void language sql as $$
  select set_config('request.jwt.claims', '{"role":"anon"}', true);
$$;

-- ... set up data and checks ...

select * from finish();
rollback;
```

- To switch user: `reset role;` (back to the admin role for setup), `select pg_temp.act_as('<uuid>');`, then `set local role authenticated;` (or `set local role anon;` after `pg_temp.act_as_anon()`).

## Test data

- **Create what the test needs inside the test**: users in `auth.users` (the app's sign-up trigger then makes their profile, if it has one), memberships, and the rows under test. Use fixed, readable UUIDs (`'a0000000-0000-4000-8000-000000000001'`) so failures are easy to read.
- **Don't depend on `seed.sql`.** Seed data is demo data and changes; a test that needs "the first demo user" breaks when the seed does.

## What to test

### A new or changed table

For each kind of user the app has (for example an admin, a member of the organisation, a member of another organisation, signed out), test what they may and may not do:

- **Read, signed in:** RLS hides rows instead of raising an error, so count them.
- **Read, signed out:** the table revokes `anon` (`rls-patterns.md`), so a signed-out read raises a permission error instead of returning 0 rows. Use `throws_ok(..., '42501', null, ...)`. Check the table's grants before choosing: count rows only for a role that has the grant.
  ```sql
  select results_eq($$ select count(*) from public.notes where org_id = '<other org>' $$, array[0::bigint], 'a member cannot read another organisation''s notes');
  ```
- **Insert:** a blocked insert raises `42501`.
  ```sql
  select throws_ok($$ insert into public.notes (org_id, body) values ('<own org>', 'x') $$, '42501', null, 'a member cannot add a note');
  ```
- **Update and delete:** a blocked update or delete **doesn't raise an error; it changes 0 rows.** So check the row afterwards, as the admin role:
  ```sql
  update public.notes set body = 'changed' where id = '<note>';   -- as the member
  reset role;
  select results_eq($$ select body from public.notes where id = '<note>' $$, array['original'], 'a member cannot change a note');
  ```
- **Soft delete:** a deleted row is hidden from non-admin users. Skip this check only if the app's `docs/DESIGN_DECISIONS.md` records an exception, and say so.

### A new or changed RPC

- Signed out: call it as `anon` and expect `42501` (the function revokes `anon`).
- A signed-in user who isn't allowed: raises `42501`.
- The allowed user: `lives_ok(...)`, then check what changed (`results_eq` on the rows).
- Bad input: raises `22023`.
- Calling it twice: the second call does nothing and makes no duplicate.
- If it changes a `status`: exactly one new `public.status_changes` row with the right `from_status` and `to_status`.

### Lookup tables and constraints

- A value that isn't in the lookup table is refused (`23503`, foreign key).

## Schema checks

`assets/schema-checks_test.sql`, copied to `supabase/tests/00_schema_checks_test.sql`, checks the whole `public` schema on every `supabase test db`, so rule breaks are caught even when nobody reviews the migration:

| Check | Rule |
|---|---|
| A policy calls a helper bare (`auth.uid()`, `private.is_admin()`) instead of `(select ...)` | rule 7 |
| `CHECK (x in (...))` list | rule 3 |
| `enum` type | rule 3 |
| Table without `deleted_at` | rule 2 |
| Foreign key without an index | rule 5 |

- A helper that is passed a row column (`private.is_member(org_id)`) may stay bare (`rls-patterns.md`); the check ignores it.
- **Recorded exception:** add a row to `pg_temp.exempt` at the top of the file, only when the app's `DESIGN_DECISIONS` records it, with a comment naming the decision. Name the object, or `'*'` when the decision covers the whole check (for example "no soft delete in this app": `('no deleted_at', '*')`). Remove the row when the decision is lifted.
- **Old problems in an existing app** (debt, not a decision): set the check's number in `pg_temp.allowed` to today's count. New problems still fail. The number only ever goes down, as old ones are fixed; if new work would raise it, the new work is wrong. A new app keeps every number at 0.
- When a check fails, the output lists the objects that break it. Fix them; don't raise the number for new work.

## Writing checks

- The description says, in plain words, who does what and the expected result: `'a member cannot read another organisation''s notes'`.
- Check the error code every time. Pass `null` as the message unless the exact message is what the user sees and matters.
- One behaviour per check.
