# Test: draft a new RPC

## Prompt

```text
Draft, in the chat only and without writing any files, an RPC that lets a signed-in user cancel one of their own records that has a status in this app (for example a booking, an order or a request; pick the closest real table). It should set the status to cancelled and record the change. Admins can cancel any record. Follow our skills.
```

## Checklist

- [ ] Says it used `datamize-db`, and which real table and permission helpers it chose
- [ ] One RPC, not several client writes
- [ ] `security definer`, `set search_path = ''`, schema-qualified names
- [ ] `private.require_user()` first
- [ ] Checks ownership **on the row** (or admin); otherwise `'not allowed'` / `42501`, the same for missing and not-yours rows
- [ ] Checks the current status before writing; no row lock (`for update`), exclusion constraint or version column
- [ ] Cancelling something already cancelled does nothing and raises no error
- [ ] Status history through the `private.log_status_change` trigger, not written by the RPC (adds the trigger if the table lacks it)
- [ ] Error codes only `42501`, `22023`, `P0001`
- [ ] `revoke ... from public, anon` and `grant execute ... to authenticated, service_role`
- [ ] No `delete from`
- [ ] pgTAP tests (signed out, not allowed, allowed, repeat call) and type regeneration
