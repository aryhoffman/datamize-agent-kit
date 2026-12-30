---
name: datamize-security
description: Datamize security rules for any web or mobile app on Supabase, whatever the framework. Use when writing or reviewing sign-in, permissions, server endpoints, edge functions, webhooks, environment variables, input handling or error messages. Apply the rules without being asked.
---

# Datamize security rules

These rules hold in any framework. Use the framework's own way of doing each one; the app's `docs/DESIGN_DECISIONS.md` (or equivalent) says which framework and libraries it uses.

**Two places code runs.** Code in the **browser** (or a mobile app) can be read and changed by anyone. Code on the **server** (server endpoints, server-rendered pages, background jobs, Supabase edge functions, database functions) is under our control. Every rule below follows from that line.

## Rules

1. **The database is the last line of defence.** Every table has RLS, and every write that the browser can't be trusted with goes through an RPC that checks the caller. The database rules are in `datamize-db` (`rls-patterns.md`, `functions-and-rpc.md`); don't restate them here.
2. **Grants are a separate gate from RLS.** RLS filters rows; it does not stop a role that was granted a table or function. Review grants, not just policies: revoke `anon` and `PUBLIC` from every public table, function and sequence, and grant `anon` only what a genuine pre-sign-in flow needs, per object. A `SECURITY DEFINER` function granted to `anon` runs with no row protection unless it guards the caller itself. The foundation in `datamize-db` (`rls-patterns.md`) already revokes `anon` by default; don't restate the SQL here.
3. **Who is signed in is checked on the server.** Server code verifies the user with Supabase Auth on every request (for example `supabase.auth.getUser()`, or verifying the JWT), never from data the browser sends. Hiding a button in the browser is convenience, not security.
4. **Sign-up requires a confirmed code.** On Supabase, set `auth.sms.enable_confirmations = true`, turn off providers the app does not use (e.g. the email provider), and never rely on auto-confirm. Verify `GET /auth/v1/settings` shows `phone_autoconfirm: false` on every environment, hosted included — a `config push` can silently re-open it.
5. **What they may do is checked on every path.** Every server endpoint and edge function checks that this user may read or change **this record** (owner, role, organisation), for reads as well as writes.
6. **Check every input at the boundary.** Validate request bodies, URL and query parameters, uploaded files, webhook payloads and RPC arguments with a schema (the app's validation library) before using them. RPCs validate again inside the database.
7. **Storage buckets are access-controlled like tables.** Buckets are private by default; never a public bucket for user data. Access to `storage.objects` is scoped by RLS the same way tables are, so a private bucket with no object policies is still a gap. Scope who may read or write which object by owner, role or organisation.
8. **Secrets never reach the browser.** The Supabase service-role key and every other secret live only in server code, edge function secrets or CI secrets. Only the Supabase anon (publishable) key may be in browser code. A variable the build tool exposes to the browser (a public prefix in the env file, or anything bundled into client code) is never a secret. `.env` files with real values are never committed.
9. **Webhooks prove who sent them.** An edge function or endpoint that a third party calls verifies the provider's signature or shared secret before doing anything, and rejects the request otherwise.
10. **Errors are safe to show.** Users see a short message; logs on the server get the detail. Never send stack traces, SQL, tokens or other users' data to the browser. Never log passwords, tokens or personal data.
11. **Report by severity.** When reviewing, list findings as Critical, High, Medium, Low, each with the file, the problem and the fix. Critical and High first.

Checklist: `references/auth-and-rls-checklist.md`.
