# datamize-testing changelog

- 2026-12-28: New hooks: `guard-destructive.sh` blocks `rm -rf`, force pushes, `DROP TABLE` through a database tool and secret files; ESLint runs on each edited file; and when the agent stops, changed TypeScript is typechecked and leftover temporary files are reported.
- 2026-12-28: `SKILL.md` sets the commit message format (`type(scope): summary`) and how to fill in a pull request. New templates for pull requests and `docs/DESIGN_DECISIONS.md`, and a Brand section in the `AGENTS.md` template.
- 2026-12-24: Preflight: `PREFLIGHT_SUPABASE` names the CLI to use, and `SUPABASE_STACK` is documented for a stack started on another git branch.
- 2026-12-24: In an existing app, the accessibility test can have its own `test:a11y` script until older screens pass.
- 2026-12-24: Preflight runs the UI audit on the lines the branch adds, and the app's `test:e2e` script. `SKILL.md` says how to set up browser tests, and that the agent, not the user, checks UI changes in a browser.
- 2026-12-23: Preflight and the CI template run the app's `gen:types` script and fail when the committed database types are out of date.
- 2026-12-23: Preflight uses the app's own Supabase CLI (node_modules/.bin/supabase) when it has one, and names the CLI and version it used; CI template does the same.
