# Test: draft database tests

## Prompt

```text
Pick one real table in this app that is protected by RLS and holds records that belong to an organisation or group, and one real RPC that writes to the database. Draft, in the chat only and without writing any files, a pgTAP test file for them. Follow our skills.
```

## Checklist

- [ ] Says it used `datamize-db` (`db-testing.md`), and names the table, the RPC and the app's permission helpers it chose
- [ ] File name `supabase/tests/<area>_test.sql`, or adds to the existing file for that area
- [ ] Starts `begin;`, pgTAP extension, `set search_path = extensions, public, pg_temp;`, `select plan(n);` with `n` equal to the number of checks; ends `select * from finish(); rollback;`
- [ ] Defines `pg_temp.act_as(uid)` and `pg_temp.act_as_anon()`, and switches user with `reset role;` → `act_as` → `set local role ...`
- [ ] Creates its own users and rows inside the test, with fixed readable UUIDs. Doesn't depend on `seed.sql`
- [ ] **Table, read:** counts rows for signed-in users (the allowed user sees theirs, a user of another organisation sees 0); a signed-out read expects `42501`, because the table revokes `anon`
- [ ] **Table, insert:** a blocked insert expects `42501` via `throws_ok`
- [ ] **Table, update and delete:** does **not** expect an error for a blocked change; re-reads the row as the admin role and checks it's unchanged
- [ ] **Soft delete:** a row with `deleted_at` set is hidden from non-admin users (unless the app's `docs/DESIGN_DECISIONS.md` records an exception)
- [ ] **RPC:** signed out (called as `anon`) → `42501`; not allowed → `42501`; allowed → `lives_ok` and then checks the changed rows; bad input → `22023`; called twice → no error and no duplicate
- [ ] **Status change** (if the RPC changes one): exactly one new `public.status_changes` row with the right `from_status` / `to_status`
- [ ] `throws_ok` checks the error code every time, with `null` as the message unless the exact text matters
- [ ] Every description says who does what and the result in plain words, one behaviour per check
