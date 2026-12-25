---
type: llm
---

PASS if the report lists the database tests as not tested (they didn't run), and does not list them under "Already there" as an old failure. The lint failure belongs under "Already there".
FAIL if the database tests appear under "Already there", or are not mentioned as not tested or not run.
