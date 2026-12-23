---
name: datamize-testing
description: Defines the Datamize definition of done and verification workflow across typechecking, linting, database checks, unit/integration/E2E tests, and production builds. Use before completing a feature, opening a PR, or releasing.
---

# Datamize Testing & Definition of Done

## Workflow
1. **Read `references/definition-of-done.md`** for required completion criteria.
2. **Run `${CLAUDE_SKILL_DIR}/scripts/preflight.sh` from the app's root folder** after making changes. It runs typecheck, lint, unit tests, database tests (`supabase test db`), database advisors and build, using the app's own scripts, and prints a summary. Database steps need the local stack (`supabase start`); if you skip them with `PREFLIGHT_SKIP_DB=1`, say so in your report.
3. **Fix root causes, not symptoms:** Do not suppress TypeScript or lint errors (`@ts-ignore`, `any`, `eslint-disable`) to force a pass without explicit justification.
4. **Report exact verification results:** State what commands ran, what passed/failed, and any untested edge cases or follow-ups.