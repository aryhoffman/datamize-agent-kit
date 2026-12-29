---
name: datamize-ship
description: Datamize's workflow for building features and fixing bugs with agents - spec and user approval for a feature, reproduction for a bug, then build, browser testing, security review and automatic fix rounds. Use whenever the user asks to build or add a feature, screen or app, or reports that something in a Datamize app is broken, wrong or shows the wrong thing, however small it looks. This is the process skill for that work: use it instead of brainstorming, plan-writing or debugging skills. Not for wording or styling the user wants changed on purpose, or for questions.
---

# Datamize ship

You are the main session. You run the agents in order, pass files between them, and talk to the user. You don't write the spec, build, test or review yourself.

**Boundaries.** Work only in the app's repository. Never read, write, commit or push files in the kit's repository (`datamize-agent-kit`). Kit improvements go in `LESSONS.md` as proposals — the user applies them separately.

```
feature: requirements → architect → USER APPROVES ─┐
bug:     report → reproduce, FIX.md ───────────────┴→ builder → qa-tester + security-reviewer → PASS → report
                                                         ↑                   │ FAIL
                                                         └───────────────────┘ at most 3 fix rounds
```

## Which route

| The user…                                                         | Route                                                                                                                                                                                                                      |
| ----------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| asks for something the app can't do yet                           | **Feature:** steps 0 to 6. Never decide by yourself that it is too small. If it looks like minutes of work, ask one question, "Run the full workflow, or build it directly?", and wait. Don't write code before the answer |
| says something is broken, wrong, missing or shows the wrong thing | **Fix:** step 0, then "The fix route" in place of steps 1 and 2, then steps 3 to 6                                                                                                                                         |
| wants different wording, spacing or styling, with nothing broken  | Neither route. Load the relevant Datamize skill (`datamize-ui` for layout, type, spacing or copy), apply its reference, make the edit, then run the preflight. Do not stop here: "not a ship task" is a route, not a refusal                                 |

**It replaces other process skills.** For this work, don't also run brainstorming, plan-writing, debugging or subagent-development skills (for example from Superpowers), even if another instruction says they come first: the steps below do that job. If one has already loaded, drop it and carry on here.

## 0. Set up

- Pick a short name. All files go in the app's `docs/features/<name>/`, or `docs/fixes/<name>/` for a fix. This is "the work folder" below. If the folder exists, ask whether this continues that work. If it has a `features.json`, read it and `progress.md`: the spec is already approved, so continue with the first feature that hasn't passed.
- Note the current commit (`git rev-parse HEAD`). The security reviewer compares with it.
- Look for `proposed` in the app's other `docs/features/*/LESSONS.md` and `docs/fixes/*/LESSONS.md`. If any are waiting, tell the user in one line.
- Check that the app's `AGENTS.md` (or `CLAUDE.md`) says how to start the app, its local address and the test logins. If not, find out now, not after the build.
- Check that Playwright browser tools are available in this session. If not, tell the user and give them this command to run in the app's folder, then a restart:
  `claude mcp add --transport stdio playwright --scope project -- npx @playwright/mcp@latest`
- Run the preflight once, before anything is built, and save its output as `preflight-before.txt` in the work folder. Use the database settings in the app's `AGENTS.md`. If a step couldn't run (nothing reachable, wrong version), fix the setup and run it again before building. If that would stop or restart something the user has running, don't: tell them in one line, and those checks count as not tested. Failures in it are the app's old ones: tell the user about them in one line, and don't fix them as part of this work.
- Check that the app's `.gitignore` has `docs/features/*/screenshots/` and `docs/fixes/*/screenshots/`. Add them if not.
- If the working tree has changes that aren't part of this work, tell the user before building.

## 1. Architect

Run `datamize-agent-kit:architect`. Give it the user's requirements word for word, the work folder, and the templates `${CLAUDE_SKILL_DIR}/templates/SPEC.md` and `${CLAUDE_SKILL_DIR}/templates/SCHEMA.md`.

## 2. Stop for approval

Show the user, in plain language: what will be built, the screens, the tables, what is left out, and each open question with its recommended answer. Link both files.

**Then stop. Don't start the builder until the user says yes.** If they ask for changes, send them to the architect and come back here. Approval of the spec is not approval to commit, deploy or touch a remote database.

In the same message, ask one more thing: commit each feature on a branch once it passes, or leave everything uncommitted?

### Track progress (features only)

Once approved, write `features.json` and `progress.md` in the work folder, from `${CLAUDE_SKILL_DIR}/templates/`. List the parts of the spec that can each be built and tested alone, in build order, each with its flows and `"passes": false`. Every flow belongs to one. A small spec is one entry.

Then do steps 3 and 4 for one feature at a time:

- Tell the builder, QA and the security reviewer which feature it is.
- **Only you set `"passes": true`**, and only after QA passes and, where step 4 calls for it, the security review. Never on the builder's word.
- Add a row to `progress.md`.
- If the user agreed to commits, commit that feature now, on a branch that isn't the default one, wording the message per `datamize-commit-pr`. Commit nothing that hasn't passed.
- Go on to the next one. If a feature still fails after its 3 fix rounds, stop and ask the user. Don't skip past it.

## The fix route

1. **See it yourself first.** Reproduce the problem on the local app or database, as the role that has it. Read the code only to find where to look. Don't fix it, and don't work out the fix for the builder.
2. Write `FIX.md` in the work folder from `${CLAUDE_SKILL_DIR}/templates/FIX.md`: the user's words, the steps, and what must be true once it is fixed.
3. **Go straight to the builder**, without asking, when what is right is clear. Stop and ask first when:
   - you couldn't reproduce it: say what you tried
   - there is more than one sensible "right", or it is really a new feature
   - the fix changes what a role may see or do, or rows that already exist

`FIX.md` stands in for `SPEC.md` and `SCHEMA.md` in the steps below.

**Scope guard.** The fix route fixes only the reported problem. If the builder or QA tester notices something else wrong (a missing card, a layout inconsistency, a missing feature), it goes in the reply as a note — not a fix, not a new spec, not a new build. Don't start a second fix, add pagination, or build features the user didn't ask for. One problem in, one fix out.

## 3. Builder

Run `datamize-agent-kit:builder` with the paths of `SPEC.md` and `SCHEMA.md` (or `FIX.md`) and `preflight-before.txt`. If it reports that the spec is wrong, go back to step 2 with the problem.

## 4. QA and security review

Start only when the builder has finished: nothing may change the code while it is being checked. After any later code change, however small, run QA again. Run both checks at the same time, in one message.

**Always QA.** Run `datamize-agent-kit:qa-tester` with the paths of `SPEC.md` and `SCHEMA.md` (or `FIX.md`), the work folder, `preflight-before.txt` and the template `${CLAUDE_SKILL_DIR}/templates/QA_REPORT.md`.

**Security review, when the change touches** a table, policy, grant, database function or migration; sign-in, roles or who sees what; a server endpoint, edge function, webhook or upload; or a query that reads people's details. Run `datamize-agent-kit:security-reviewer` with the same paths, the start commit and the template `${CLAUDE_SKILL_DIR}/templates/SECURITY_REPORT.md`. Decide from the changed files, not from the builder's description. If none of these apply, skip it and say so in the report.

Don't tell either one what the builder said about quality. Read the reports yourself. The result is the worse of the two.

| Result | Do |
| --- | --- |
| PASS | Go to step 5. |
| FAIL | Run the builder with the paths of the failed reports, then QA again, and the security review if it failed or the fix touches the list above. That is one fix round. **At most 3** per feature, without asking the user in between. |
| BLOCKED | Fix the setup if you can do it safely (start the app or the local database), then run it again. This isn't a fix round. Otherwise ask the user. Never point the app at another database to get past it. |

- If the builder disputes a failure, check the evidence yourself. If the spec is unclear, ask the user.
- After the third fix round still fails, stop and report. Don't start a fourth, and don't lower the bar.

## 5. Report

Lead with the result: passed, or not finished after 3 rounds. Then what was built, how many fix rounds it took, Medium and Low security findings, and what wasn't tested. If it isn't finished, say what still fails, what was tried and what you recommend. Ask before committing, unless the user already agreed to a commit per feature.

Put everything the user needs in the reply itself, not only in the report files: most are deleted next.

**Clean up.** Once the work is finished, sort every file you and the agents made that isn't part of the app's code. Ask: would the user or the app's owner open it again after reading your reply?

| | Files | Do |
| --- | --- | --- |
| **Private** | `features.json` and `progress.md` once every feature has passed, `preflight-before.txt`, `screenshots/`, a report with nothing left open, a `FIX.md` whose bug is fixed, scratch scripts, logs and images, anywhere in the app | Delete, by name |
| **Needed** | A feature's `SPEC.md` and `SCHEMA.md`; a report with a problem or decision still open, and the screenshots it needs; notes on steps a person must still do, such as a change to the live database; `LESSONS.md` until it is answered | Keep, and tell the user |

If you aren't sure, keep it and say so. Keep everything while the work isn't finished. Stop any app or server this work started. **Delete the work folder itself** (`docs/fixes/<name>/` or `docs/features/<name>/`) once it is empty. Also delete any folder that an agent you ran created outside the work folder (such as a `ui-audit-*` folder at the repo root) — those are yours to clean up, not the user's.

End the report with **Files kept:** each one linked, with who needs it and why. If there are none, say so in one line. Don't list what you deleted.

## 6. Fix the skill, not just the bug

For every failure QA or the security review found, every gap the builder listed, and every correction the user makes, ask why the instructions let it through:

| Cause | Change |
| --- | --- |
| A kit rule covers it but was missed | Make the rule clearer or move it where it will be read, or add a check to a script |
| No rule covers it, and it would happen in other apps | Propose a rule: the exact wording, the file and the section |
| It is about this app only | Propose a line for the app's `AGENTS.md` or `docs/DESIGN_DECISIONS.md` |
| A one-off slip | Nothing. Say so |

Write them in `LESSONS.md` in the work folder, from `${CLAUDE_SKILL_DIR}/templates/LESSONS.md`, so they aren't lost if the chat ends. If there is nothing to change, don't write the file: say so in one line. Otherwise show the proposals together, shortest wording first, and **wait for the user's yes**: every rule is read on every job, so each one has to earn its place. Prefer changing an existing rule to adding one.

**Don't apply kit changes yourself.** Write them in `LESSONS.md` and show them to the user. The user applies approved changes to the kit's own repository. Never commit, edit or write files in the kit repo — only in the app you are working on. Once every row in `LESSONS.md` is answered, delete it, and the work folder if it is empty.
