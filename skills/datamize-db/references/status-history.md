# Status History Tracking

Status: decided (2026-12-22), from Misameach (`public.status_changes`, `private.log_status_change`, triggers on `households`, `volunteers` and `sessions`).

Every table with a `status` column that matters for auditing, reporting or support records each change in **one shared table**, written by **one shared trigger**. Do not create a separate `<entity>_status_history` table per entity.

## The shared table (one per app)

```sql
create table public.status_changes (
  id uuid primary key default gen_random_uuid(),
  entity text not null,                       -- table name, e.g. 'sessions'
  entity_id uuid not null,                    -- id of the row that changed
  from_status text,                           -- null when the row was created
  to_status text not null,
  changed_by uuid references public.profiles (id),
  changed_at timestamptz not null default now(),
  reason text,
  deleted_at timestamptz
);
create index status_changes_entity_idx on public.status_changes (entity, entity_id);
create index status_changes_changed_by_idx on public.status_changes (changed_by);
```

- RLS on, read-only for the roles that need it (staff). Nobody gets insert, update or delete through the API: only the trigger writes.

## The shared trigger function

```sql
create function private.log_status_change()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' or new.status is distinct from old.status then
    insert into public.status_changes (entity, entity_id, from_status, to_status, changed_by)
    values (tg_argv[0], new.id,
            case when tg_op = 'INSERT' then null else old.status end,
            new.status, (select auth.uid()));
  end if;
  return new;
end;
$$;
```

## Adding history to a table

One trigger per table, passing the table name:

```sql
create trigger <table>_status_log
  after insert or update of status on public.<table>
  for each row execute function private.log_status_change('<table>');
```

- Add it in the same migration that creates the table or its `status` column.
- Because it is a trigger, every path that changes the status is recorded (RPC, direct update, staff tool), and the history row is saved in the same transaction as the change. An RPC never writes to `status_changes` itself.
- A pgTAP test checks that a status change leaves exactly one `status_changes` row with the right `entity`, `from_status` and `to_status`.

## Not decided yet

- How an RPC records a `reason`: the trigger leaves `reason` empty. Until this is decided, ask the user before adding a way to fill it.
