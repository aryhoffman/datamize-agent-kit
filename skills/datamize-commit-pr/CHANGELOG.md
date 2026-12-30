# datamize-commit-pr changelog

- 2026-12-30: Added the fallback `templates/pull_request_template.md` the skill referenced but was missing (sections: Summary, Checks, Database and access, Notes).
- 2026-12-30: PR Summary now written as a one-line "why" lead followed by a short list of `-` bullet points (one terse noun-phrase bullet per change), not a prose paragraph.
- 2026-12-28: New skill. Extracts the commit-message and pull-request format out of `datamize-testing` into its own skill that triggers on commit/PR work, and adds the `git diff main...HEAD` step so the message is written from the actual diff. `datamize-testing` and `datamize-ship` now point here.
