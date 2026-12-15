---
name: datamize-security
description: Audits React, Next.js, and Supabase code for authentication, authorization, Row Level Security (RLS), input validation, secret exposure, and safe error handling. Use when implementing auth flows, Server Actions, Route Handlers, API endpoints, data queries, or environment variables.
---

# Datamize Security Audit

## Workflow
1. **Verify server-side identity & permissions:**
   - Authenticate users on the server via `supabase.auth.getUser()` for protected server reads and mutations; do not rely solely on client UI state or unverified session claims.
   - Enforce authorization checks (ownership, role, organization/tenant membership) on every read, update, and delete path.
2. **Validate inputs & protect secrets:**
   - Validate all external inputs (Server Action payloads, Route Handler bodies/params, query inputs) with strict schemas (e.g., Zod) before use.
   - Ensure service-role / secret keys are never prefixed with `NEXT_PUBLIC_` or imported into Client Components.
3. **Sanitize errors & verify RLS:**
   - Return safe, user-appropriate error messages without leaking stack traces, tokens, or raw SQL internals.
   - Confirm RLS is enabled and scoped properly on every Supabase table accessed by clients.
4. **Report by severity:** Prioritize Critical/High vulnerabilities first with exact remediation steps.