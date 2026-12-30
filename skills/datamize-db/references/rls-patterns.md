# RLS patterns

This file is the only owner of RLS rules in the kit. `datamize-security` and `datamize-supabase` point here.

Examples use a neutral app: users belong to organisations (`org_id`), and `private.is_admin()` and `private.my_org_ids()` are that app's helpers. Use your app's own helpers and names.

## Every table in an exposed schema

- `alter table ... enable row level security` in the same change that creates the table. No table ships without it.
- Revoke what the table must not allow: `revoke all on <table> from anon;` and grant `authenticated` only the operations it has policies for. `assets/foundation.sql` already revokes `anon` from the public-schema default privileges and all existing public objects, so new objects grant `anon` nothing by default; grant `anon` only what a pre-sign-in flow genuinely needs, per object.
- Write **one policy per operation** (`select`, `insert`, `update`, `delete`). Never `for all`. Name them `<table>_<operation>` (e.g. `notes_delete`).
- Every policy names its role: `to authenticated` (or `to anon` for the rare public read). A policy with no `to` clause also runs for `anon` requests and costs time on every one.
- `update` policies have both `using` (which rows can be changed) and `with check` (what they may become).
- `select` policies for non-admin users include `deleted_at is null` (soft delete, see `standard-columns.md`).

## Helper functions

Put permission logic in helper functions, not repeated inside each policy.

- Helpers live in the `private` schema, which the API does not expose (created by `assets/foundation.sql`). Never create a `security definer` function in `public`: anyone could call it through the API.
- Shape (the table and role names are an example):

  ```sql
  create or replace function private.is_admin()
  returns boolean
  language sql
  stable
  security definer
  set search_path = ''
  as $$
    select exists (
      select 1 from public.org_members
      where user_id = (select auth.uid()) and role = 'admin' and deleted_at is null
    );
  $$;
  ```

- `security definer` lets the helper read the membership table without running that table's own RLS (faster, and no circular policies).
- `set search_path = ''` is required on every `security definer` function, and every name inside is schema-qualified (`public.org_members`, not `org_members`).
- Mark helpers `stable` (they read, never write).
- Inside the helper, write `(select auth.uid())`, not `auth.uid()`.

## Grants on the `private` schema

- **Policy and RPC helpers** need `grant execute ... to authenticated`, because a policy runs as the caller. Grant them by name: `grant execute on function private.is_admin() to authenticated;`. Never `grant execute on all functions in schema private`.
- **Trigger functions** never get `execute` for `authenticated` or `anon`. A trigger does not need it to fire.
- **Every function in `private`** revokes `execute` from `public` and `anon`. `assets/foundation.sql` sets `alter default privileges in schema private revoke execute on functions from public`, so new functions start closed. Without it, Postgres gives every new function to `public`.

## Wrap calls in `select` (performance)

Postgres runs a bare function call once **per row**. Wrapped in `select`, it runs once per query and reuses the answer.

| Write | Not |
|---|---|
| `using ((select auth.uid()) = user_id)` | `using (auth.uid() = user_id)` |
| `using ((select private.is_admin()))` | `using (private.is_admin())` |
| `using (org_id in (select private.my_org_ids()))` | `using (org_id = any(private.my_org_ids()))` |

- Wrap only functions whose answer does **not** depend on the row (no row column passed in). A helper that takes `org_id` as an argument cannot be wrapped; check its speed with `explain analyze` instead, or rewrite it as an `in (select ...)` list.
- Index every column a policy filters on (`user_id`, `org_id`, ...).
- The `(select ...)` wrap is for **policies and function bodies only**. Never in a column default: Postgres rejects a subquery there (`cannot use subquery in DEFAULT expression`). Write `created_by uuid default auth.uid()`, not `default (select auth.uid())`.

## Policies are for security, not filtering

- The app query still filters (`.eq('org_id', id)`). Do not rely on RLS alone to narrow results: the planner can use the explicit filter and the index.

## Before finishing

- A pgTAP test covers each new or changed policy (see `db-testing.md`): another user cannot read or change the row; the allowed role can.
- `supabase db advisors --type all --fail-on warn` shows no RLS or `auth_rls_initplan` findings, and the schema checks pass (`db-testing.md`).
