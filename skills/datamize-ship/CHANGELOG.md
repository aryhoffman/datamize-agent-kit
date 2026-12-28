# datamize-ship changelog

## 2026-12-28

- A feature build is tracked in the work folder (`features.json`, `progress.md`), one part at a time, and can be picked up in a new chat. Only the main session marks a part as passed, after QA and any security review; the write guard stops the agents from editing those files. Commits happen only if the user agreed, after a pass, on a branch.

## 2026-12-25

- Clean up now sorts files into private (deleted) and needed by the user or the app's owner (kept, and listed in the report with the reason). The builder and both reviewers delete their own scratch files too.
- **Scope guard** on fix route: fix only the reported problem, don't add features or fix unrelated issues.
- **Kit boundary**: agents must never write to the kit repo. Lessons go in `LESSONS.md` as proposals; the user applies them.
- Builder: don't add features beyond `FIX.md`; note extras in the reply.
- QA tester: unrelated issues don't cause FAIL or trigger fix rounds on a bug fix.

## 2026-12-24

- Working files (`FIX.md`, reports, preflight output, screenshots) are deleted after the report, and `LESSONS.md` once it is answered. `SPEC.md` and `SCHEMA.md` stay.
- `qa-tester`: for a bug fix, tests only what `FIX.md` lists and the screens that changed. `datamize-testing` › "Test data": delete test records by id only.
- From the first real fix: QA starts only when the builder has finished; the preflight from before the build must really run; a check that couldn't run is "Not tested"; fewer screenshots, kept out of git; a shorter QA list for fixes.
- New: the fix route. A bug is reproduced, written up in `FIX.md`, fixed everywhere it occurs with a test that failed first, then checked like a feature.
- New: the `security-reviewer` agent and `SECURITY_REPORT.md`, run next to QA when a change touches data access, sign-in or server code.
- New: `LESSONS.md` per piece of work, `docs/lessons.md` in the kit, and `evals/`.
- New: the workflow (architect, approval, builder, QA, at most 3 fix rounds), its three agents in `agents/`, the templates, and `hooks/guard-agent-writes.sh`.
- A plain request ("build this feature") starts the workflow: Claude no longer decides alone that a feature is too small, and the workflow replaces brainstorming and planning skills.
- The builder invokes another fitting skill when the Datamize skills don't cover something, and lists the gap so a rule can be proposed.
