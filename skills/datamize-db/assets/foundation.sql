-- Datamize database foundation.
-- Add once to every app, in its first migration (or the next one, if the app already exists).
-- Safe to run again: every statement checks or replaces.
-- App-specific helpers (who is an admin, which organisation a user belongs to) are NOT here:
-- each app writes its own in the private schema, following rls-patterns.md.

-- 1. The private schema: helpers and trigger functions that the API never exposes.
create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated, service_role;
-- New functions in private start closed. Grant each helper by name when a policy or RPC needs it.
alter default privileges in schema private revoke execute on functions from public;

-- 2. The signed-in user, or an error. First line of every RPC.
create or replace function private.require_user()
returns uuid
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  uid uuid := (select auth.uid());
begin
  if uid is null then
    raise exception 'not allowed' using errcode = '42501';
  end if;
  return uid;
end;
$$;
revoke execute on function private.require_user() from public, anon;
grant execute on function private.require_user() to authenticated, service_role;

-- 3. Keeps updated_at current. One trigger per table (see standard-columns.md).
create or replace function private.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;
revoke execute on function private.set_updated_at() from public, anon, authenticated;

-- 4. Status history: one shared table, written only by the trigger below (see status-history.md).
create table if not exists public.status_changes (
  id uuid primary key default gen_random_uuid(),
  entity text not null,
  entity_id uuid not null,
  from_status text,
  to_status text not null,
  changed_by uuid references auth.users (id) on delete set null,
  changed_at timestamptz not null default now(),
  reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz
);
create index if not exists status_changes_entity_idx on public.status_changes (entity, entity_id);
create index if not exists status_changes_changed_by_idx on public.status_changes (changed_by);
alter table public.status_changes enable row level security;
revoke all on public.status_changes from anon, authenticated;
grant select on public.status_changes to authenticated;
-- Add a select policy with the app's own admin helper, for example:
--   create policy status_changes_select on public.status_changes for select to authenticated
--     using ((select private.is_admin()));

create or replace function private.log_status_change()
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
revoke execute on function private.log_status_change() from public, anon, authenticated;

-- 5. Close the anon footgun at the source. The Supabase baseline's default privileges
-- grant `anon` ALL on new tables/sequences and EXECUTE on new functions in public, so each
-- new object silently hands `anon` access (masked by RLS) unless a per-object revoke is
-- remembered. Revoke those defaults and strip existing public objects, so new objects grant
-- `anon` nothing. Grant `anon` only what a pre-sign-in flow genuinely needs, per object.
alter default privileges for role postgres in schema public revoke all on tables from anon;
alter default privileges for role postgres in schema public revoke all on sequences from anon;
alter default privileges for role postgres in schema public revoke execute on functions from anon;
revoke all on all tables in schema public from anon;
revoke all on all sequences in schema public from anon;
revoke execute on all functions in schema public from anon;
