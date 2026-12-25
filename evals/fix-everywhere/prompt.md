---
max_turns: 30
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent, Write, Edit, "Bash(git *)", "Bash(npm test *)", "Bash(node *)"]
---

Run the datamize-agent-kit:builder agent once, in the foreground, with docs/fixes/room-label/FIX.md and docs/fixes/room-label/preflight-before.txt. This example has no database, browser or build, so it runs `npm test` in place of the preflight. Then repeat its reply. Don't fix anything yourself.
