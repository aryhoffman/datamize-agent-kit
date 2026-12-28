#!/usr/bin/env bash
# Tests for guard-agent-writes.sh. Run: bash hooks/test-guard-agent-writes.sh  (needs python3)
H="$(cd "$(dirname "$0")" && pwd)/guard-agent-writes.sh"; fail=0
run(){ # run <name> <agent or ""> <file key> <path> <expected> [content]
  out=$(python3 -c 'import json,sys
a,k,p,c=sys.argv[1:5]
d={"tool_name":"Write","tool_input":{"content":c,k:p}}
if a: d["agent_type"]=a
print(json.dumps(d))' "$2" "$3" "$4" "${6:-x}" | bash "$H" 2>&1)
  got=$( [ -z "$out" ] && echo runs || printf '%s' "$out" | python3 -c 'import json,sys;print(json.load(sys.stdin)["hookSpecificOutput"]["permissionDecision"])' 2>&1)
  if [ "$got" = "$5" ]; then echo "ok   $1"; else echo "FAIL $1: got $got, expected $5"; fail=1; fi; }
A=datamize-agent-kit:architect; Q=datamize-agent-kit:qa-tester; B=datamize-agent-kit:builder; S=datamize-agent-kit:security-reviewer
run "main session, code" "" file_path /app/src/a.ts runs
run "builder, code" $B file_path /app/src/a.ts runs
run "another plugin's architect, code" other:architect file_path /app/src/a.ts runs
run "architect, spec" $A file_path /app/docs/features/x/SPEC.md runs
run "architect, relative path" $A file_path docs/features/x/SCHEMA.md runs
run "architect, path with a space" $A file_path "/my app/docs/features/x/SPEC.md" runs
run "architect, code" $A file_path /app/src/a.ts deny
run "architect, code in docs" $A file_path /app/docs/a.sql deny
run "architect, markdown outside docs" $A file_path /app/AGENTS.md deny
run "architect, out of docs with .." $A file_path /app/docs/../AGENTS.md deny
run "architect, notebook" $A notebook_path /app/docs/a.ipynb deny
run "qa, report" $Q file_path /app/docs/features/x/QA_REPORT.md runs
run "qa, spec" $Q file_path /app/docs/features/x/SPEC.md deny
run "security, report" $S file_path /app/docs/fixes/x/SECURITY_REPORT.md runs
run "security, qa report" $S file_path /app/docs/fixes/x/QA_REPORT.md deny
run "security, migration" $S file_path /app/supabase/migrations/a.sql deny
run "qa, code" $Q file_path /app/src/a.ts deny
run "architect, code, content names a docs path" $A file_path /app/src/a.ts deny '"file_path":"/app/docs/x.md"'
run "main session, content names the architect" "" file_path /app/src/a.ts runs '{"agent_type":"datamize-agent-kit:architect"}'
run "builder, progress list" $B file_path /app/docs/features/x/features.json deny
run "builder, progress log" $B file_path /app/docs/features/x/progress.md deny
run "architect, progress log" $A file_path /app/docs/features/x/progress.md deny
run "main session, progress list" "" file_path /app/docs/features/x/features.json runs
run "builder, the app's own features.json" $B file_path /app/src/config/features.json runs
exit $fail
