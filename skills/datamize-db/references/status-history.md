# Status history

Every table with a `status` column records each change in **one shared table**, written by **one shared trigger**. Do not create a separate history table per entity.

Both come from `assets/foundation.sql`:

- `public.status_changes` (`entity`, `entity_id`, `from_status`, `to_status`, `changed_by`, `changed_at`, `reason`, plus the standard columns). RLS on; read-only for the roles that need it; nobody writes through the API.
- `private.log_status_change()`, a trigger function that inserts one row whenever `status` is set or changes.

## Adding history to a table

One trigger per table, passing the table name:

```sql
create trigger <table>_status_log
  after insert or update of status on public.<table>
  for each row execute function private.log_status_change('<table>');
```

- Add it in the same migration that creates the table or its `status` column.
- Because it is a trigger, every path that changes the status is recorded (RPC, direct update, admin tool), and the history row is saved in the same transaction as the change. An RPC never writes to `status_changes` itself.
- Add a `select` policy on `status_changes` using the app's own admin helper, once per app.
- A pgTAP test checks that a status change leaves exactly one `status_changes` row with the right `entity`, `from_status` and `to_status`.

## Not decided yet

- How an RPC records a `reason`: the trigger leaves `reason` empty. Ask the user before adding a way to fill it.
