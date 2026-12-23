# datamize-testing changelog

- 2026-12-23: Preflight and the CI template run the app's `gen:types` script and fail when the committed database types are out of date.
- 2026-12-23: Preflight uses the app's own Supabase CLI (node_modules/.bin/supabase) when it has one, and names the CLI and version it used; CI template does the same.
