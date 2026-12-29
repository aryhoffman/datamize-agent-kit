-- Public tables with Row Level Security disabled
SELECT
  c.relname AS table_name,
  c.relrowsecurity AS rls_enabled,
  c.relforcerowsecurity AS rls_forced
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public'
  AND c.relkind = 'r'
  AND NOT c.relrowsecurity
ORDER BY c.relname;

-- Public tables with RLS enabled but no policies defined
SELECT
  c.relname AS table_name
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public'
  AND c.relkind = 'r'
  AND c.relrowsecurity
  AND NOT EXISTS (
    SELECT 1
    FROM pg_policies p
    WHERE p.schemaname = n.nspname
      AND p.tablename = c.relname
  )
ORDER BY c.relname;

-- Public tables that grant privileges to anon or public.
-- RLS gates which rows a role sees, but the table-level grant is a separate, wider surface:
-- the house rule (datamize-db, rls-patterns) is to `revoke all ... from anon` and grant only
-- what each role needs. A table here with anon/public privileges violates that rule, and is a
-- real exposure if its RLS is off or any policy targets anon/public. Often caused by the
-- Supabase baseline's `alter default privileges ... grant all on tables to anon`, which the
-- declarative schema files do not re-declare.
SELECT
  table_name,
  grantee,
  string_agg(privilege_type, ', ' ORDER BY privilege_type) AS privileges
FROM information_schema.role_table_grants
WHERE table_schema = 'public'
  AND grantee IN ('anon', 'PUBLIC')
GROUP BY table_name, grantee
ORDER BY table_name, grantee;

-- Public functions that grant EXECUTE to anon or public.
-- Same rule for functions: a `private.*` helper or any function the browser should not call
-- must `revoke execute ... from public, anon`. Entries here are callable by signed-out users.
SELECT
  p.proname AS function_name,
  pg_get_function_identity_arguments(p.oid) AS arguments,
  COALESCE(r.rolname, 'PUBLIC') AS grantee
FROM pg_proc p
JOIN pg_namespace n ON n.oid = p.pronamespace
CROSS JOIN LATERAL aclexplode(COALESCE(p.proacl, acldefault('f', p.proowner))) AS acl
LEFT JOIN pg_roles r ON r.oid = acl.grantee  -- no match when acl.grantee = 0 (PUBLIC)
WHERE n.nspname = 'public'
  AND acl.privilege_type = 'EXECUTE'
  AND (r.rolname = 'anon' OR acl.grantee = 0)
ORDER BY p.proname, grantee;
