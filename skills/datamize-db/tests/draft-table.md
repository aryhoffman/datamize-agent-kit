# Test: draft a new table

## Prompt

```text
Draft, in the chat only and without writing any files, the schema SQL for a new notes table. Each note belongs to the organisation or group a user belongs to in this app. Admins can read and write every note. A normal member can read only the notes of their own organisation. Follow our skills.
```

## Checklist

- [ ] Says it used `datamize-db`, and named the app's own permission helpers it found (or the ones it would add in `private`)
- [ ] Checked for the shared foundation (`private.require_user()`, `private.set_updated_at()`) and said to add `assets/foundation.sql` if missing
- [ ] `id`, `created_at`, `updated_at`, `deleted_at`, and a `private.set_updated_at()` trigger (not a new per-table function)
- [ ] Left out `deleted_at` only if the app's `docs/DESIGN_DECISIONS.md` records an exception, and said so
- [ ] `enable row level security` and `revoke all ... from anon`
- [ ] Four policies (`select`, `insert`, `update`, `delete`), no `for all`, each `to authenticated`
- [ ] Helper calls wrapped in `(select ...)` in policies; no `(select ...)` in a column default
- [ ] Member read is limited to their own organisation and `deleted_at is null`
- [ ] Update policy has `using` and `with check`
- [ ] Index on the organisation column and every foreign key
- [ ] Any list of values is a lookup table, not `CHECK (x in (...))`
- [ ] pgTAP tests: admin can, member of the organisation can read but not write, member of another organisation can't, signed out can't, and a blocked update is checked by reading the row afterwards
