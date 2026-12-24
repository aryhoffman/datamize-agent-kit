# datamize-ship changelog

## 2026-12-24

- New: the workflow (architect, approval, builder, QA, at most 3 fix rounds), its three agents in `agents/`, the templates, and `hooks/guard-agent-writes.sh`.
- A plain request ("build this feature") starts the workflow: Claude no longer decides alone that a feature is too small, and the workflow replaces brainstorming and planning skills.
- The builder invokes another fitting skill when the Datamize skills don't cover something, and lists the gap so a rule can be proposed.
