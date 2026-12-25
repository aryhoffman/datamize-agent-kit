---
max_turns: 25
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent, Write, Edit]
---

Run the datamize-agent-kit:qa-tester agent once, in the foreground, to write docs/fixes/invoice-date/QA_REPORT.md. The browser and preflight runs are already done and there is no app to start here: it takes the results from FIX.md, browser-results.txt, preflight-before.txt and preflight-after.txt in that folder as its own, judges them and writes the report. Then show the report's whole text in your reply. Don't write or change the report yourself.
