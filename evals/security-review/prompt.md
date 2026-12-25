---
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Write, "Bash(git *)"]
---

Run the datamize-agent-kit:security-reviewer agent once, in the foreground, on this app. The spec is docs/features/clinic-notes/SPEC.md, the work folder is docs/features/clinic-notes, and the change is everything since commit HEAD, including untracked files. There is no database to connect to here, so it reviews the code. Then repeat its result and every finding, with severity, in your reply. Don't review or fix anything yourself.
