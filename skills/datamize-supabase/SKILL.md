---
name: datamize-supabase
description: Guides Datamize Supabase workflows including declarative schema changes, migration generation, staging-to-production promotion, and security/performance advisor checks. Use when working with Supabase CLI, migrations, schema diffs, environments, or database advisors.
---

# Datamize Supabase Workflow

## Workflow
1. **Isolate environments:** Never run destructive commands or unreviewed schema pushes directly against production. Validate changes on local/staging first.
2. **Follow declarative & migration discipline:**
   - Keep schema changes reproducible in version-controlled SQL migrations.
   - Inspect generated diffs (`supabase db diff` / migration SQL) carefully before applying.
   - Run `${CLAUDE_SKILL_DIR}/scripts/audit-db.sql` and Squawk lint rules (`${CLAUDE_SKILL_DIR}/assets/.squawk.toml`) on migrations when available.
3. **Run advisors & verification:**
   - Check Supabase security and performance advisors for missing RLS, permissive policies, unindexed foreign keys, or unused/duplicate indexes.
   - Verify generated TypeScript types stay in sync with schema changes.