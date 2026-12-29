# datamize-commit-pr changelog

- 2026-12-28: New skill. Extracts the commit-message and pull-request format out of `datamize-testing` into its own skill that triggers on commit/PR work, and adds the `git diff main...HEAD` step so the message is written from the actual diff. `datamize-testing` and `datamize-ship` now point here.
