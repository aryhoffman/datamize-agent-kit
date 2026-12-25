# Lessons

What the agents got wrong, and what changed in the kit because of it. One row per lesson, newest first, added after the user has said yes or no. Rejected ones stay, so they aren't proposed again.

- **Found in** names the app and the piece of work. The rule itself stays free of app names.
- **Guarded by** is what fails if the mistake comes back: a case in `evals/`, a script check or a hook test. "None" means only the wording protects it.
- App-only lessons don't belong here. They go in that app's `AGENTS.md`.

| Date | What went wrong | Found in | Change | Guarded by | Status |
| --- | --- | --- | --- | --- | --- |
| 2026-12-25 | Agents matched Today's card but missed that Team's card had a different border — only compared with two screens | Misameach, Waiting page fix (user review) | `lists.md`: card must have visible border matching the app; `review.md` step 5: check all screens with the same section kind; `builder.md`: search for existing card constant | None | approved |
| 2026-12-25 | `docs/DESIGN_DECISIONS.md` still described /approvals as a board with columns | Misameach, Waiting page fix | App `docs/DESIGN_DECISIONS.md`: updated to match the new layout | None | approved (app only) |
| 2026-12-25 | Database checks can't run from a git worktree | Misameach, Waiting page fix | App `AGENTS.md`: added a note about worktree database limitation | None | approved (app only) |
| 2026-12-25 | A long badge spilled out of its fixed-height pill | Misameach, Waiting page fix | `datamize-ui` › `lists.md`, Links and badges: badge grows with text, never fixed height | `e2e/waiting.spec.ts` in the app | approved |
| 2026-12-25 | The clean-up rule deleted working files by a fixed list, so a report someone still needed could go too | User's correction | `datamize-ship` › step 5, Clean up: delete private files, keep needed ones and say why; the same in `builder`, `qa-tester` and `security-reviewer` | None | approved |
| 2026-12-24 | A list page had bare sections and far-off buttons while a similar page used cards. Nobody compared the two | Misameach, Waiting and Today | `datamize-ui` › `lists.md`, Row, and `review.md`, step 5; the same check in `qa-tester` and `builder` | None | approved |
| 2026-12-24 | Working files and screenshots were left in the app after the work was done | Misameach, "family family" fix | `datamize-ship` › step 5, Clean up | None | approved |
| 2026-12-24 | The builder deleted test events by name and time instead of by id. All were from the same run, so nothing was lost | Misameach, "family family" rerun | `datamize-testing` › Test data: delete by id only | None | approved |
| 2026-12-24 | The shorter QA list for fixes didn't apply when a fix changed a save, and QA ran an accessibility scan the fix didn't need | Misameach, "family family" rerun | `qa-tester` › Test: "For a bug fix, stay small" | None | approved |
| 2026-12-24 | Screens added "family" to a saved name that already had it | Misameach, "family family" fix | `datamize-ui` › `content.md`, Voice: show a saved name exactly as it is | None in the kit; unit tests in the app | approved |
| 2026-12-24 | QA started while the builder was still editing | Misameach, "family family" fix | `datamize-ship` › step 4: start only when the builder has finished. Followed in the rerun | None | approved |
| 2026-12-24 | The preflight from before the fix never reached the database | Misameach, "family family" fix | `datamize-ship` › step 0: use the app's database settings, and rerun a step that couldn't run. Followed in the rerun | None | approved |
| 2026-12-24 | Checks that couldn't run were listed as old failures | Misameach, "family family" fix | `qa-tester` › Test: they go under "Not tested". Followed in the rerun | `evals/qa-could-not-run` | approved |
| 2026-12-24 | 56 screenshots in a folder that gets committed | Misameach, "family family" fix | `qa-tester` › Test, step 4, and `datamize-ship` › step 0. Rerun: 14, none in git | None | approved |
| 2026-12-24 | A small fix took 10 minutes | Misameach, "family family" fix | `qa-tester` › Then: a shorter list for fixes. **Not solved:** the rerun took 13.5 minutes | None | approved |
| 2026-12-24 | Asked in plain words for a small feature, Claude decided it was too small and built it without a spec | Throwaway test app | `datamize-ship` › "Which route": never decide that alone; the SessionStart message names the skill | `evals/route-feature` | approved |
| 2026-12-24 | Failures the app already had could be blamed on new work | Misameach, setup | `datamize-ship` › step 0 saves the preflight from before the build; QA compares with it | None | approved |
| 2026-12-25 | Muted text was 4.32:1 on tinted surfaces — agents picked the wrong token | Lesson 2, accessibility | `datamize-ui/references/tokens.md` › muted text rule extended with tinted-surface guidance | None | approved |
| 2026-12-25 | Calendar library shipped nested buttons, wrong roles, any-key activation | Lesson 2, accessibility | `datamize-ui/references/accessibility.md` › keyboard section: third-party widget rule | None | approved |
| 2026-12-25 | Calendar page had no h1 — rule didn't cover missing visible titles | Lesson 2, accessibility | `datamize-ui/references/accessibility.md` › structure: screen-reader-only h1 for titleless pages | None | approved |
| 2026-12-25 | a11y scan listed as a known failure, hiding new regressions | Lesson 2, accessibility | App-only: AGENTS.md updated (scan passes, keep it passing) | None | approved |
| 2026-12-25 | Builder didn't load repo's UI skills | Lesson 2, accessibility | One-off slip, AGENTS.md already covers it | None | rejected |
| 2026-12-25 | Builder built bare rows without a card wrapper — rule existed in lists.md but builder didn't trigger it | Lesson 3, Waiting page | `builder.md` › reinforced: "Every section is a card" moved into the builder's card-search step so it triggers before building, not only when already making a card | None | approved |
| 2026-12-25 | Agents kept finding more problems and fixing them (pagination, row dividers, count badges) instead of stopping after the reported fix passed | Lesson 4, card-wrapping retest | Scope guard on fix route, kit boundary (agents never write to kit repo), builder and QA scoped to `FIX.md` only | `evals/route-bug` | approved |
