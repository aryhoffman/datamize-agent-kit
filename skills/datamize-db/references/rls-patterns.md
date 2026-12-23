# RLS patterns

Status: decided (2026-12-22), from Misameach (`private.is_staff()`,
`private.my_household_ids()` and 18 more helpers; 103 policies; pgTAP tests in
`supabase/tests/`).

This file is the only owner of RLS rules in the kit. `datamize-security` and
`datamize-supabase` point here.

## Every table in an exposed schema

- `alter table ... enable row level security` in the same change that creates
  the table. No table ships without it.
- Revoke what the table must not allow: `revoke all on <table> from anon;` and
  grant `authenticated` only the operations it has policies for.
- Write **one policy per operation** (`select`, `insert`, `update`, `delete`).
  Never `for all`. Name them `<table>_<operation>` (e.g. `assignments_delete`).
- Every policy names its role: `to authenticated` (or `to anon` for the rare
  public read). A policy with no `to` clause also runs for `anon` requests and
  costs time on every one.
- `update` policies have both `using` (which rows can be changed) and
  `with check` (what they may become).
- `select` policies for non-staff users include `deleted_at is null` (soft delete, see `standard-columns.md`).

## Helper functions

Put permission logic in helper functions, not repeated inside each policy.

- Helpers live in the `private` schema, which the API does not expose. Never
  create a `security definer` function in `public`: anyone could call it through
  the API.
- Shape:

  ```sql
  create or replace function private.is_staff()
  returns boolean
  language sql
  stable
  security definer
  set search_path = ''
  as $$
    select exists (
      select 1 from public.team_members
      where user_id = (select auth.uid()) and role in ('admin', 'staff')
    );
  $$;
  ```

- `security definer` lets the helper read the roles table without running that
  table's own RLS (faster, and no circular policies).
- `set search_path = ''` is required on every `security definer` function, and
  every name inside is schema-qualified (`public.team_members`, not
  `team_members`).
- Mark helpers `stable` (they read, never write).
- Inside the helper, write `(select auth.uid())`, not `auth.uid()`.

## Grants on the `private` schema

From the Misameach RPC review (2026-12-22): two functions created after a one-off revoke kept `execute` for `anon`, and a bulk grant gave `authenticated` every trigger function.

- **Policy helpers** need `grant execute ... to authenticated` (and `grant usage on schema private to authenticated`), because a policy runs as the caller.
- **Trigger functions** never get `execute` for `authenticated` or `anon`. A trigger does not need it to fire.
- **Every function in `private`** revokes `execute` from `public` and `anon`. Set this once, so functions added later are covered too:

  ```sql
  alter default privileges in schema private revoke execute on functions from public;
  revoke execute on all functions in schema private from public, anon;
  ```

- Grant helpers by name (`grant execute on function private.is_staff() to authenticated;`), never `grant execute on all functions in schema private`.

## Wrap calls in `select` (performance)

Postgres runs a bare function call once **per row**. Wrapped in `select`, it
runs once per query and reuses the answer.

| Write                                                         | Not                                                      |
| ------------------------------------------------------------- | -------------------------------------------------------- |
| `using ((select auth.uid()) = user_id)`                       | `using (auth.uid() = user_id)`                           |
| `using ((select private.is_staff()))`                         | `using (private.is_staff())`                             |
| `using (household_id in (select private.my_household_ids()))` | `using (household_id = any(private.my_household_ids()))` |

- Wrap only functions whose answer does **not** depend on the row (no row column
  passed in). A helper that takes `household_id` as an argument cannot be
  wrapped; check its speed with `explain analyze` instead.
- Index every column a policy filters on (`user_id`, `household_id`, ...).
- The `(select ...)` wrap is for **policies and function bodies only**. Never in a column default: Postgres rejects a subquery there (`cannot use subquery in DEFAULT expression`). Write `created_by uuid default auth.uid()`, not `default (select auth.uid())`.

## Policies are for security, not filtering

- The app query still filters (`.eq('household_id', id)`). Do not rely on RLS
  alone to narrow results: the planner can use the explicit filter and the
  index.

## Before finishing

- A pgTAP test covers each new or changed policy (see `db-testing.md`): another
  user cannot read or change the row; the allowed role can.
- `supabase db advisors --type all --fail-on warn` shows no RLS or
  `auth_rls_initplan` findings.
