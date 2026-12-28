#!/usr/bin/env bash
# Datamize kit: keeps three of the kit's agents to the files they own.
# Claude Code runs this before every Write, Edit and NotebookEdit (PreToolUse). It reads the tool call as JSON on stdin.
#
#   datamize-agent-kit:architect   may write only .md files inside a docs/ folder
#   datamize-agent-kit:qa-tester   may write only QA_REPORT.md inside a docs/ folder
#   datamize-agent-kit:security-reviewer   may write only SECURITY_REPORT.md inside a docs/ folder
#   everyone else                  not affected
#
# No kit agent may write a work folder's features.json or progress.md: only the main session records what passed.
#
# It covers the file tools only. The QA tester and the security reviewer also have Bash (to start the app, run the
# preflight and query the local database); their instructions, not this hook, stop them from changing files that way.

input=$(cat)
# Quotes inside JSON strings are escaped (\"), so these match only real keys, never text being written.
agent=$(printf '%s' "$input" | tr '\n' ' ' | grep -Eo '(^|[^\\])"agent_type"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed -E 's/.*"([^"]*)"$/\1/')
path=$(printf '%s' "$input" | tr '\n' ' ' | grep -Eo '(^|[^\\])"file_path"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed -E 's/.*"([^"]*)"$/\1/')
case "$agent:/$path" in
  datamize-agent-kit:*/docs/features/*/features.json|datamize-agent-kit:*/docs/features/*/progress.md)
    printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Datamize kit: only the main session records progress. Say in your reply what you finished."}}\n'
    exit 0 ;;
esac

case "$agent" in
  datamize-agent-kit:architect) allowed="markdown files in docs/. Put it in SPEC.md or SCHEMA.md, or leave it to the builder" ;;
  datamize-agent-kit:qa-tester) allowed="QA_REPORT.md in docs/. Report the problem there; the builder fixes it" ;;
  datamize-agent-kit:security-reviewer) allowed="SECURITY_REPORT.md in docs/. Report the problem there; the builder fixes it" ;;
  *) exit 0 ;;
esac

case "$path" in
  *..*) ;;
  docs/*|*/docs/*)
    case "$agent:$path" in
      *:architect:*.md) exit 0 ;;
      *:qa-tester:*/QA_REPORT.md) exit 0 ;;
      *:security-reviewer:*/SECURITY_REPORT.md) exit 0 ;;
    esac ;;
esac

printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Datamize kit: this agent may write only %s."}}\n' "$allowed"
exit 0
