---
name: datamize-db
description: Enforces Datamize house database rules, naming conventions, lookup tables, status history tracking, and standard columns across Postgres/Supabase schemas and migrations. Use when designing tables, writing SQL migrations, or querying/mutating database entities.
---

# Datamize Database Rules

## Workflow
1. **Read house reference docs first** when creating or altering tables:
   - `references/standard-columns.md`
   - `references/lookup-tables.md`
   - `references/status-history.md`
   - `references/seed-and-migrations.md` (whenever you touch `seed.sql` or add rows in a migration)
   - `references/rls-patterns.md` (whenever you create a table, or write or change a policy or a helper function)
   - `references/functions-and-rpc.md` (whenever you write a database function, an RPC or a trigger)
2. **Pair with official Supabase Postgres guidance:** Cross-reference official Supabase Postgres/RLS best practices for indexing, foreign keys, query plans, and policy performance.
3. **Check conventions before generating SQL:**
   - Use consistent snake_case naming for tables, columns, indexes, constraints, and triggers.
   - Include standard audit/lifecycle columns where required.
   - Index foreign keys and frequent filter/sort columns.
   - Avoid destructive drops or unguarded backfills without explicit migration steps.