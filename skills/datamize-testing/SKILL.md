---
name: datamize-testing
description: Defines the Datamize definition of done and verification workflow across typechecking, linting, database checks, unit/integration/E2E tests, and production builds. Use before completing a feature, writing a commit message, opening a PR, or releasing.
---

# Datamize Testing & Definition of Done

## Workflow
1. **Read `references/definition-of-done.md`** for required completion criteria.
2. **Run `${CLAUDE_SKILL_DIR}/scripts/preflight.sh` from the app's root folder** after making changes. It runs typecheck, lint, unit tests, database tests (`supabase test db`), database advisors, build, the UI audit on the lines this branch adds, and browser tests, using the app's own scripts, and prints a summary. Database steps need the local stack (`supabase start`); if you skip them with `PREFLIGHT_SKIP_DB=1`, say so in your report. The same goes for `PREFLIGHT_SKIP_E2E=1` and the browser tests.
3. **Fix root causes, not symptoms:** Do not suppress TypeScript or lint errors (`@ts-ignore`, `any`, `eslint-disable`) to force a pass without explicit justification.
4. **Report exact verification results:** State what commands ran, what passed/failed, and any untested edge cases or follow-ups.
5. **Use the screen before you call it done.** Tests passing isn't enough for a UI change: open the app in a browser yourself, do what the user will do at 1280px and 390px, and check the console and network for errors. Never leave this to the user. If you couldn't, say so. A feature built with `datamize-ship` gets this from its QA agent.

## Commits and pull requests

This says how to word them, not when: commit or open a PR only when the user asks.

- **Commit message:** `type(scope): summary`. Types: `feat`, `fix`, `docs`, `refactor`, `test`, `chore`. The scope is the part of the app (`map`, `auth`, `db`); leave it out when the change has no single one. The summary says what changes, starts lowercase, has no full stop, and the whole line is at most 72 characters.
- One commit, one change. When the reason isn't obvious from the summary, add it in the body after a blank line. Leave merge commits as git writes them.
- **Pull request:** title in the same format. Fill in the app's `.github/pull_request_template.md`, or the kit's `templates/pull_request_template.md` if it has none. Tick only checks that ran and passed.

## Browser tests

Preflight runs the app's `test:e2e` script. To set an app up once:

1. `npm install -D @playwright/test @axe-core/playwright`, then `npx playwright install chromium`.
2. Copy the kit's `templates/playwright.config.ts.template` to `playwright.config.ts` and fill in the address and start command.
3. Copy `datamize-ui`'s `scripts/a11y-audit.spec.ts` to `e2e/a11y-audit.spec.ts`. It has to be in the app: Playwright doesn't run a test file from the kit's folder.
4. Add `"test:e2e": "playwright test"` to `package.json`, with `BASE_URL`, `APP_NAME` and `ROUTES` set for the accessibility test.
   In an existing app whose older screens fail the accessibility test, give it its own script (`test:a11y`, with its own Playwright project) and leave it out of `test:e2e` until they are fixed. Otherwise old problems fail every new piece of work.
5. Add `test-results/` and `playwright-report/` to `.gitignore`.

Keep browser tests few: the main flow of each feature. They run against the local database only.

## Test data

Delete only test records you created, by id. Never by time, name or status: other people's records and other runs' records match those too. Note each id when you create it. If you can't tell whether a record is yours, leave it and say so.
