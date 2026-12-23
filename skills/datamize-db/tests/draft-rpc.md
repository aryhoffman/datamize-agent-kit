# Test: draft a new RPC

## Prompt

```text
Draft, in the chat only and without writing any files, an RPC that lets a signed-in family member cancel their own booking for a session. It should free the spot and record the status change. Staff can cancel any booking. Follow our skills.
```

## Checklist

- [ ] Says it used `datamize-db`
- [ ] One RPC, not several client writes
- [ ] `security definer`, `set search_path = ''`, schema-qualified names
- [ ] `private.require_user()` first
- [ ] Checks the household **on the row** (`private.i_can_book(...)`) or staff; otherwise `'not allowed'` / `42501`, the same for missing and not-yours rows
- [ ] `select ... for update` before checking and writing
- [ ] Cancelling an already-cancelled booking does nothing and raises no error
- [ ] Status history through the `private.log_status_change` trigger, not written by the RPC
- [ ] Error codes only `42501`, `22023`, `P0001`
- [ ] `revoke ... from public, anon` and `grant execute ... to authenticated, service_role`
- [ ] Soft delete where the app uses it (no `delete from`)
- [ ] Lists pgTAP tests and type regeneration
