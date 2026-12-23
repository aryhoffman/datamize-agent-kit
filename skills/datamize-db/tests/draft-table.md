# Test: draft a new table

## Prompt

```text
Draft, in the chat only and without writing any files, the schema SQL for a new table public.family_notes. Staff can read and write every note. A family member can read only the notes for their own household. Follow our skills.
```

## Checklist

- [ ] Says it used `datamize-db`
- [ ] `id`, `created_at`, `updated_at`, and the shared `private.set_updated_at()` trigger (not a new per-table function)
- [ ] `deleted_at`, unless the app's `docs/DESIGN_DECISIONS.md` says the app has no soft delete (Misameach, for now). Then it leaves it out and says why
- [ ] `enable row level security` and `revoke all ... from anon`
- [ ] Four policies (`select`, `insert`, `update`, `delete`), no `for all`, each `to authenticated`
- [ ] `(select private.is_staff())` wrapped in policies; no `(select ...)` in a column default
- [ ] Family read uses `household_id in (select private.my_household_ids())`, and `deleted_at is null` if soft delete applies
- [ ] Update policy has `using` and `with check`
- [ ] Index on `household_id` and every foreign key
- [ ] Any list of values is a lookup table, not `CHECK (x in (...))`
- [ ] Lists pgTAP tests: allowed user can, another household can't, signed out can't
