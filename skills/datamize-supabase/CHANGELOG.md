# datamize-supabase changelog

- 2026-12-30: `SKILL.md` names the CLI target explicitly — `db *` commands default to LOCAL (remote only with `--remote`), `config push|pull|diff` default to the linked REMOTE; always pass `--remote=<ref>` for production and preview first.
- 2026-12-28: `SKILL.md` links `references/environments-and-advisors.md`, which nothing pointed to.
- 2026-12-23: Guard hook understands the CLI v3 `--remote` flag (blocks `db reset --remote`; asks for remote `migration up|down|squash`, `db query`, `seed buckets`). Types rule points to `gen:types`.
