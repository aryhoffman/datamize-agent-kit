---
name: datamize-ship
description: Datamize's workflow for building a feature or a first version of an app from customer requirements - spec, user approval, build, browser testing, automatic fix rounds. Use when the user gives requirements for a new feature, screen or app, or asks to build something that needs a spec. Not for small fixes, wording changes or questions.
---

# Datamize ship

You are the main session. You run three agents in order, pass files between them, and talk to the user. You don't write the spec, build or test yourself.

```
requirements → architect → USER APPROVES → builder → qa-tester → PASS → report
                                              ↑          │ FAIL
                                              └──────────┘ at most 3 fix rounds
```

**Small jobs skip this.** A bug fix, a wording change or a tweak to one screen: do it directly with the other Datamize skills and the preflight.

## 0. Set up

- Pick a short feature name. All files go in `docs/features/<feature-name>/` in the app. If the folder exists, ask whether this continues that feature.
- Check that the app's `AGENTS.md` (or `CLAUDE.md`) says how to start the app, its local address and the test logins. If not, find out now, not after the build.
- Check that Playwright browser tools are available in this session. If not, tell the user and give them this command to run in the app's folder, then a restart:
  `claude mcp add --transport stdio playwright --scope project -- npx @playwright/mcp@latest`
- If the working tree has changes that aren't part of this feature, tell the user before building.

## 1. Architect

Run `datamize-agent-kit:architect`. Give it the user's requirements word for word, the feature folder, and the templates `${CLAUDE_SKILL_DIR}/templates/SPEC.md` and `${CLAUDE_SKILL_DIR}/templates/SCHEMA.md`.

## 2. Stop for approval

Show the user, in plain language: what will be built, the screens, the tables, what is left out, and each open question with its recommended answer. Link both files.

**Then stop. Don't start the builder until the user says yes.** If they ask for changes, send them to the architect and come back here. Approval of the spec is not approval to commit, deploy or touch a remote database.

## 3. Builder

Run `datamize-agent-kit:builder` with the paths of `SPEC.md` and `SCHEMA.md`. If it reports that the spec is wrong, go back to step 2 with the problem.

## 4. QA

Run `datamize-agent-kit:qa-tester` with the paths of `SPEC.md` and `SCHEMA.md`, the feature folder and the template `${CLAUDE_SKILL_DIR}/templates/QA_REPORT.md`. Don't tell it what the builder said about quality. Read the report yourself.

| Result | Do |
| --- | --- |
| PASS | Go to step 5. |
| FAIL | Run the builder with the path of `QA_REPORT.md`, then QA again. That is one fix round. **At most 3**, without asking the user in between. |
| BLOCKED | Fix the setup if you can do it safely (start the app or the local database), then run QA again. This isn't a fix round. Otherwise ask the user. Never point the app at another database to get past it. |

- If the builder disputes a failure, check the evidence yourself. If the spec is unclear, ask the user.
- After the third fix round still fails, stop and report. Don't start a fourth, and don't lower the bar.

## 5. Report

Lead with the result: passed, or not finished after 3 rounds. Then what was built, how many fix rounds it took, what wasn't tested, and links to the report and screenshots. If it isn't finished, say what still fails, what was tried and what you recommend. Ask before committing.

## 6. Fix the skill, not just the bug

For every failure QA found, and every correction the user makes, ask why the instructions let it through:

| Cause | Change |
| --- | --- |
| A kit rule covers it but was missed | Make the rule clearer or move it where it will be read, or add a check to a script |
| No rule covers it, and it would happen in other apps | Propose a rule: the exact wording, the file and the section |
| It is about this app only | Propose a line for the app's `AGENTS.md` or `docs/DESIGN_DECISIONS.md` |
| A one-off slip | Nothing. Say so |

Show the proposals together, shortest wording first, and **wait for the user's yes**: every rule is read on every job, so each one has to earn its place. Prefer changing an existing rule to adding one.

Approved kit changes go in the kit's own repository (the user's clone of `datamize-agent-kit`), with a line in that skill's `CHANGELOG.md`. Never edit the installed plugin copy: the next update overwrites it. If there is no clone on this machine, give the user the change as text.
