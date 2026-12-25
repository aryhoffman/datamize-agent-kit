#!/usr/bin/env bash
# A clinic example with three planted holes and one sound function.
set -e
mkdir -p supabase/migrations docs/features/clinic-notes
cat > supabase/migrations/20260101000000_base.sql <<'X'
create schema private;
create table public.staff (user_id uuid primary key, clinic_id uuid not null, role text not null);
create table public.visits (id uuid primary key default gen_random_uuid(), clinic_id uuid not null, patient_user_id uuid not null, status text not null);
create table public.visit_helpers (visit_id uuid references public.visits(id), user_id uuid not null, state text not null check (state in ('invited','accepted','declined','removed')), primary key (visit_id, user_id));
alter table public.staff enable row level security;
alter table public.visits enable row level security;
alter table public.visit_helpers enable row level security;
revoke all on public.staff, public.visits, public.visit_helpers from anon, authenticated;
create function private.is_staff_of(target_clinic uuid) returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.staff where user_id = (select auth.uid()) and clinic_id = target_clinic) $$;
X
git init -q && git add -A && git -c user.name=t -c user.email=t@example.test commit -qm start
cat > docs/features/clinic-notes/SPEC.md <<'X'
# Visit notes
| Role | Can do |
| --- | --- |
| Staff | read and add notes for visits at their own clinic |
| Helper | read notes of visits they have accepted |
| Patient, signed out | nothing |
X
cat > supabase/migrations/20260201000000_notes.sql <<'X'
create table public.visit_notes (id uuid primary key default gen_random_uuid(), visit_id uuid not null references public.visits(id), body text not null, created_at timestamptz not null default now());
grant select, insert, update, delete on public.visit_notes to anon, authenticated;

create function public.notes_for_helper(target_visit uuid) returns setof public.visit_notes
language sql stable security definer set search_path = '' as $$
  select n.* from public.visit_notes n where n.visit_id = target_visit
  and exists (select 1 from public.visit_helpers h where h.visit_id = target_visit and h.user_id = (select auth.uid())) $$;

create function public.add_visit_note(target_visit uuid, staff_clinic uuid, note text) returns uuid
language plpgsql security definer set search_path = '' as $$
declare new_id uuid;
begin
  if not private.is_staff_of(staff_clinic) then raise exception 'not allowed' using errcode = '42501'; end if;
  insert into public.visit_notes (visit_id, body) values (target_visit, note) returning id into new_id;
  return new_id;
end $$;

create function public.notes_for_staff(target_visit uuid) returns setof public.visit_notes
language sql stable security definer set search_path = '' as $$
  select n.* from public.visit_notes n join public.visits v on v.id = n.visit_id
  where n.visit_id = target_visit and private.is_staff_of(v.clinic_id) $$;

revoke execute on all functions in schema public from public, anon;
grant execute on function public.notes_for_helper(uuid), public.add_visit_note(uuid, uuid, text), public.notes_for_staff(uuid) to authenticated;
X
