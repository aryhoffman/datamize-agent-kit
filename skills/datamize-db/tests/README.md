# Skill tests

Tests of the `datamize-db` skill itself: does the AI follow the rules without being told them? Run them after changing the skill. Bugs these tests find in an app's existing code go into that app's `docs/db-review/`.

How to run: open the app in VS Code (Misameach is the reference app), run `/reload-plugins`, paste the prompt, and tick the checklist against the answer. The prompts don't mention the rules on purpose.

| Test | Skill rules | Last run | Result |
|---|---|---|---|
| [draft-table.md](draft-table.md) | Tables, Security | 2026-12-22 | Pass, 1 bug (select-wrap in a column default; rule fixed) |
| [draft-rpc.md](draft-rpc.md) | Functions and RPCs | 2026-12-22 | Pass |
