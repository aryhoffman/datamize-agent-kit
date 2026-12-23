-- Datamize schema checks: catches database rule breaks automatically on every `supabase test db`.
-- Copy to supabase/tests/00_schema_checks_test.sql in the app. Checks the public schema only.
--
--   1. Policies call permission helpers bare instead of (select ...)      (datamize-db rule 7)
--   2. CHECK (x in (...)) lists instead of a lookup table                (rule 3)
--   3. enum types instead of a lookup table                               (rule 3)
--   4. Tables without deleted_at                                          (rule 2)
--   5. Foreign keys without an index                                      (rule 5)
--
-- Two places to edit, both near the top:
--   pg_temp.exempt  - a permanent exception recorded in the app's DESIGN_DECISIONS. One row per object,
--                     or name '*' when the decision covers the whole check (e.g. "no soft delete in this app").
--   pg_temp.allowed - old problems an existing app hasn't fixed yet. Set a number to today's count;
--                     new problems still fail. Lower it as old ones are fixed. New apps keep every number at 0.
-- When a check fails, the output lists the objects that break it.

begin;
create extension if not exists pgtap with schema extensions;
set search_path = extensions, public, pg_temp;

select plan(5);

create temp table exempt (kind text, name text);
-- insert into pg_temp.exempt values ('no deleted_at', 'public.audit_log');  -- example: one table
-- insert into pg_temp.exempt values ('no deleted_at', '*');  -- example: DESIGN_DECISIONS "<decision title>"

create temp table allowed (kind text primary key, n int not null);
insert into pg_temp.allowed values
  ('bare helper call', 0),
  ('check list',       0),
  ('enum type',        0),
  ('no deleted_at',    0),
  ('unindexed fk',     0);

create temp view issue as
with pol as (
  -- Policy text with every (select ...) call removed: what is left is called once per row.
  select p.schemaname, p.tablename, p.policyname,
         regexp_replace(coalesce(p.qual, '') || ' ' || coalesce(p.with_check, ''),
                        '\(\s*SELECT\s+[a-z_0-9]+\.[a-z_0-9]+\([^()]*\)\s+AS\s+[a-z_0-9]+\s*\)', '', 'gi') as bare
  from pg_policies p
  where p.schemaname = 'public'
)
select 'bare helper call'::text as kind, format('%I on %I.%I', policyname, schemaname, tablename) as name
from pol
-- auth.uid(), auth.jwt(), private.is_admin(), private.has_role('admin'::text): no row column passed in.
where bare ~* '(auth|private)\.[a-z_0-9]+\((\s*''[^'']*''(::[a-z_ ]+)?\s*,?)*\)'
union all
select 'check list', format('%I on public.%I', c.conname, (select relname from pg_class where oid = c.conrelid))
from pg_constraint c
where c.contype = 'c' and c.connamespace = 'public'::regnamespace
  and pg_get_constraintdef(c.oid) ~* '= ANY \(\(?ARRAY\[|\sIN \('
union all
select 'enum type', format('public.%I', t.typname)
from pg_type t
where t.typtype = 'e' and t.typnamespace = 'public'::regnamespace
union all
select 'no deleted_at', format('public.%I', r.relname)
from pg_class r
where r.relnamespace = 'public'::regnamespace and r.relkind in ('r', 'p')
  and not exists (select 1 from pg_attribute a
                  where a.attrelid = r.oid and a.attname = 'deleted_at' and not a.attisdropped)
union all
select 'unindexed fk', format('%I on public.%I', c.conname, (select relname from pg_class where oid = c.conrelid))
from pg_constraint c
where c.contype = 'f' and c.connamespace = 'public'::regnamespace
  and not exists (
    select 1 from pg_index i
    where i.indrelid = c.conrelid
      and (string_to_array(i.indkey::text, ' ')::int2[])[1:array_length(c.conkey, 1)] @> c.conkey
      and (string_to_array(i.indkey::text, ' ')::int2[])[1:array_length(c.conkey, 1)] <@ c.conkey);

create temp view found as
select a.kind, a.n as allowed,
       count(i.name) filter (where e.name is null)::int as n,
       string_agg(i.name, ', ' order by i.name) filter (where e.name is null) as names
from pg_temp.allowed a
left join pg_temp.issue i on i.kind = a.kind
left join pg_temp.exempt e on e.kind = i.kind and e.name in (i.name, '*')
group by a.kind, a.n;

select cmp_ok(n, '<=', allowed, 'Policies call helpers as (select ...), never bare') from pg_temp.found where kind = 'bare helper call';
select cmp_ok(n, '<=', allowed, 'No CHECK (x in (...)) lists: use a lookup table')    from pg_temp.found where kind = 'check list';
select cmp_ok(n, '<=', allowed, 'No enum types: use a lookup table')                   from pg_temp.found where kind = 'enum type';
select cmp_ok(n, '<=', allowed, 'Every table has deleted_at (soft delete)')            from pg_temp.found where kind = 'no deleted_at';
select cmp_ok(n, '<=', allowed, 'Every foreign key has an index')                      from pg_temp.found where kind = 'unindexed fk';

select diag(kind || ' (' || n || ', allowed ' || allowed || '): ' || names) from pg_temp.found where n > allowed;

select * from finish();
rollback;
