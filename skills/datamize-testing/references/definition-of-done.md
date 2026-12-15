# Definition of Done

A task is done only when:
- [ ] Requested behavior and edge cases are implemented cleanly within scope.
- [ ] TypeScript typecheck (`tsc --noEmit`), linter, and relevant tests pass.
- [ ] Production build (`next build`) succeeds when app/build changes were made.
- [ ] Database/security checks (`datamize-db`, `datamize-supabase`, `datamize-security`) are satisfied for schema, RLS, or auth/API changes.
- [ ] UI consistency and control/state checks (`datamize-ui`, `datamize-app-architecture`) are satisfied for UI changes.
- [ ] Changes are summarized clearly with any remaining risks or follow-ups noted.