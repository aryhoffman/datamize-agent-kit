---
name: datamize-supabase
description: Guides Datamize Supabase workflows including declarative schema changes, migration generation, staging-to-production promotion, and security/performance advisor checks. Use when working with Supabase CLI, migrations, schema diffs, environments, or database advisors.
---

# Datamize Supabase Workflow

## Workflow
1. **Isolate environments:** Never run destructive commands or unreviewed schema pushes directly against production. Validate changes on local/staging first.
   - What differs between local, staging and production, and what each advisor finds: `${CLAUDE_SKILL_DIR}/references/environments-and-advisors.md`.
   - Each app names its production project once, in `supabase/production-project-ref` (one line: the project ref, committed). The kit's guard hook then blocks `supabase db reset` on a remote database and `supabase link` without `--project-ref`, and asks before any remote write (`db push`, `migration repair`, `functions deploy`, `secrets set`, `config push`, and `migration up|down`, `db query` or `seed buckets` with a remote flag) to production or to an unknown target. It knows both the CLI v3 `--remote` flag and the older `--linked`, `--db-url` and `--project-ref`.
   - If the guard asks, say which project the command targets and why, and wait for the user's answer.
   - **Name the environment on every CLI command; never rely on what's linked.** In CLI v3 the defaults differ by command: `db *` (push, advisors, diff, query, lint) default to LOCAL and touch a remote only with `--remote[=<ref>]`, while `config push|pull|diff` default to the linked REMOTE. To act on production, always pass `--remote=<project-ref>` and preview first (`--dry-run`, or `config diff`); to act locally, pass no `--remote`. The flag is `--remote=<ref>`, not `--project-ref` (that is only for `supabase link`).
2. **Follow declarative & migration discipline:**
   - Keep schema changes reproducible in version-controlled SQL migrations.
   - With declarative schemas (`supabase/schemas/`), generate migrations with `supabase db schema declarative sync --no-apply`, not `supabase db diff`. Review the generated SQL, including anything flagged as destructive, before applying.
   - Run `${CLAUDE_SKILL_DIR}/scripts/audit-db.sql` and Squawk lint rules (`${CLAUDE_SKILL_DIR}/assets/.squawk.toml`) on migrations when available.
3. **Run advisors & verification:**
   - Check Supabase security and performance advisors for missing RLS, permissive policies, unindexed foreign keys, or unused/duplicate indexes.
   - Regenerate the database types with the app's `gen:types` script after every migration and commit them (`datamize-db` → `seed-and-migrations.md`, "Generated types"). Preflight fails when they are out of date.