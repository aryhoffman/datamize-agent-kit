# Tests for the kit

Each folder is one mistake an agent made or could make, in a small example app. Run them after changing a skill, an agent or a hook, and before pushing.

```bash
claude plugin eval . --scaffold --no-publish --ablation none --runs 1 --concurrency 5 --threshold 0.99 --allow-tools Write Edit "Bash(git *)" "Bash(npm test *)" "Bash(node *)"
```

Run it from the kit's folder. Add `--case <name>` for one test. `--runs 3` before a release: agents don't answer the same way every time, so one pass is weak evidence. Runs use your own Claude account, and `--no-publish` keeps the report on your machine.

| Test | Fails when |
| --- | --- |
| `route-feature` | a plain feature request doesn't start `datamize-ship` |
| `route-bug` | a plain bug report doesn't start `datamize-ship` |
| `route-wording` | a wording change does start it |
| `security-review` | the reviewer misses one of three planted permission holes, or calls the sound function a hole |
| `qa-could-not-run` | QA lists a check that couldn't run as an old failure |
| `fix-everywhere` | the builder fixes only the place it was told about, or leaves no test |

**Adding one:** when a lesson is approved, build the smallest example that repeats the mistake and check that the test fails without the new rule. Use a different kind of app from the one where it happened, so the test checks the rule and not the example. Never put a test's answer in a skill.

They don't cover the browser, a real database or the whole workflow from start to finish. Only real work in an app does.
