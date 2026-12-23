# Definition of Done

A task is done only when:
- [ ] Requested behavior and edge cases are implemented cleanly within scope.
- [ ] `preflight.sh` passes: typecheck, lint, unit tests, database tests (including the schema checks), database advisors, up-to-date database types and build (each where the app has it). Report its summary.
- [ ] Database/security checks (`datamize-db`, `datamize-supabase`, `datamize-security`) are satisfied for schema, RLS, or auth/API changes.
- [ ] UI consistency and control/state checks (`datamize-ui`, `datamize-app-architecture`) are satisfied for UI changes.
- [ ] Changes are summarized clearly with any remaining risks or follow-ups noted.