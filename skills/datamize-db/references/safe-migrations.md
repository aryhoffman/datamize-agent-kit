# Safe migrations

How to change a table that already holds real data without breaking the running app or losing rows. A table or column that has never reached production can be changed in place; these rules are for everything that has.

## Contents

- Why
- Rules
- Recipes
- Before finishing

## Why

While a release goes out, the **old** app code and the **new** schema run together (and on a rollback, the new code may meet the old schema). Each migration must work with the app version that is live when it runs. Big tables add a second risk: a statement that locks the table stops every read or write until it finishes.

## Rules

1. **Expand, then contract.** Add the new thing in one release; remove the old thing in a later release, after no deployed code uses it. Never rename, drop or change the type of something the live app reads in the same release that stops reading it.
2. **Every migration file is one transaction.** The Supabase CLI wraps each file in one. Never write `begin`, `commit` or `rollback` in a migration: a `commit` in the middle makes everything before it permanent even if a later statement fails.
3. **Set a lock timeout** at the top of any migration that alters an existing table: `set lock_timeout = '5s';`. If the table is busy, the migration fails quickly and can be retried, instead of waiting in a queue and blocking every query behind it.
4. **Never edit a migration that has been applied anywhere else** (staging, production, a teammate's database). Write a new migration that changes it.
5. **Destroying data needs the user's go-ahead**, every time: `drop table`, `drop column`, `truncate`, `delete` without a tight `where`, a type change that can lose values. Say exactly what will be lost and on which environment. Keep a copy first if there is any chance it is wanted: `create table private.<name>_backup_<yyyymmdd> as table public.<name>;` in the same migration (the `private` schema isn't exposed to the app), and drop the copy in a later release. For a full copy of the data, `supabase db dump --data-only --remote -f <file>`.
6. **Data changes are separate from schema changes** when a table is large: one migration adds the column, the backfill updates rows in batches (by `id` range), a later migration adds the constraint. Each step can be re-run without harm (`where new_col is null`).
7. **Test on realistic data before production.** `supabase db reset` proves the migration runs on an empty database, not on yours. Run it on staging (or a copy) first, and check the row counts before and after.

## Recipes

### Add a column

```sql
alter table public.tasks add column priority int;                    -- nullable: instant
alter table public.tasks add column archived boolean not null default false;  -- constant default: instant
```

A default that is different for every row (`gen_random_uuid()`, `clock_timestamp()`) rewrites the whole table. On a big table, add the column without it, backfill, then set the default.

### Make an existing column required

`set not null` on its own scans the whole table while holding a lock. Prove it first with a check that doesn't block:

```sql
set lock_timeout = '5s';
alter table public.tasks add constraint tasks_owner_not_null check (owner_id is not null) not valid;  -- instant
-- backfill: update public.tasks set owner_id = ... where owner_id is null;   (in batches if large)
alter table public.tasks validate constraint tasks_owner_not_null;   -- scans, but doesn't block writes
alter table public.tasks alter column owner_id set not null;          -- uses the check: no second scan
alter table public.tasks drop constraint tasks_owner_not_null;
```

### Add a foreign key or check to a table with data

```sql
alter table public.tasks add constraint tasks_project_fkey
  foreign key (project_id) references public.projects (id) not valid;   -- new rows checked from now on
alter table public.tasks validate constraint tasks_project_fkey;          -- old rows checked, writes not blocked
```

Add the index on the column too (rule 5 of the skill).

### Rename a column or table

Two releases:

1. Add the new column, copy the data, and keep both in step with a trigger (or have the app write both). Ship the app reading the new name.
2. Once no deployed code uses the old name, drop the trigger and the old column (with the user's go-ahead, rule 5).

For a table, the first release can instead rename the table and leave a view with the old name (`create view public.old_name with (security_invoker = true) as select * from public.new_name;`), then drop the view in the second release.

### Drop a column or table

First release: stop using it in the app, RPCs, views and policies. Second release: drop it (go-ahead, and keep a copy first, rule 5). Search the repo and the database (`pg_depend`, views, functions) for the name before dropping.

### Change a column's type

Add a new column of the new type, backfill, switch the app, drop the old one later: the rename recipe. `alter column ... type` rewrites the table under a lock, so use it directly only on small tables, and only when every old value converts without loss.

### Add an index

`create index` blocks writes to the table while it builds. On a small table that is a moment; write it in the migration as usual.

On a large live table, `create index concurrently` doesn't block writes, but it can't run inside the migration's transaction. Then:

1. With the user's go-ahead, run `create index concurrently if not exists <name> on ...;` by hand on each live environment.
2. Check it finished: `select indisvalid from pg_index where indexrelid = '<schema>.<name>'::regclass;` must be `true`. If not, `drop index concurrently <name>;` and run step 1 again.
3. Put the same statement **without** `concurrently` in the migration (`create index if not exists <name> ...`). On live environments it does nothing; on new ones it builds the index.

### Move a `CHECK (x in (...))` list or an `enum` to a lookup table

```sql
set lock_timeout = '5s';
create table public.task_statuses (
  code text primary key,
  label text not null,
  sort_order int not null unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);
-- (RLS, grants, policy and the updated_at trigger as for any table)
insert into public.task_statuses (code, label, sort_order) values
  ('open', 'Open', 1), ('done', 'Done', 2);      -- every value the check allowed

alter table public.tasks add constraint tasks_status_fkey
  foreign key (status) references public.task_statuses (code) not valid;
alter table public.tasks validate constraint tasks_status_fkey;   -- fails if a row holds a value you forgot
alter table public.tasks drop constraint tasks_status_check;
create index if not exists tasks_status_idx on public.tasks (status);
```

- First list the values actually stored (`select distinct status from public.tasks`) and include every one, not only those in the check.
- For an `enum` column, also change its type: `alter column status type text using status::text` (rewrites the table, so on a large table use the change-type recipe), then drop the type once nothing uses it.
- In the schema checks test, lower the `check list` (or `enum type`) number in `pg_temp.allowed` by one.

### Add soft delete to an existing table

```sql
alter table public.tasks add column deleted_at timestamptz;   -- instant
```

Then, in the same release: add `deleted_at is null` to the table's select policies, turn unique constraints into partial unique indexes (`... where deleted_at is null`), and change the app's delete to an update. Lower the `no deleted_at` number in the schema checks test.

### Turn on RLS for a table that has data

Write the policies **before** `enable row level security`, in the same migration. RLS with no policies hides every row from the app the moment it is on.

## Before finishing

- `supabase db reset` runs clean, and the schema checks and other tests pass (`db-testing.md`).
- Say which steps are still to come in a later release (the "contract" half), and add them to the app's to-do list.
- For anything in rule 5, the user said yes for that environment.
