#!/usr/bin/env bash
# Tests for guard-supabase.sh. Run: bash hooks/test-guard-supabase.sh  (needs python3)
H="$(cd "$(dirname "$0")" && pwd)/guard-supabase.sh"; T=$(mktemp -d); mkdir -p "$T/supabase/.temp"; fail=0
run(){ rm -f "$T/supabase/.temp/project-ref" "$T/supabase/production-project-ref"
  [ -n "$3" ] && echo "$3" > "$T/supabase/.temp/project-ref"
  [ -n "$4" ] && echo "$4" > "$T/supabase/production-project-ref"
  json=$(python3 -c 'import json,sys;print(json.dumps({"tool_name":"Bash","tool_input":{"command":sys.argv[1]}}))' "$2")
  out=$(printf '%s' "$json" | CLAUDE_PROJECT_DIR="$T" bash "$H" 2>&1)
  got=$( [ -z "$out" ] && echo runs || printf '%s' "$out" | python3 -c 'import json,sys;print(json.load(sys.stdin)["hookSpecificOutput"]["permissionDecision"])' 2>&1)
  if [ "$got" = "$5" ]; then echo "ok   $1"; else echo "FAIL $1: got $got, expected $5"; fail=1; fi; }
run "npm test" "npm test" "" "" runs
run "local reset" "supabase db reset" "" "" runs
run "remote reset --linked" "npx supabase db reset --linked" "" "" deny
run "remote reset --db-url" "supabase db reset --db-url postgres://x" "" "" deny
run "bare link" "supabase link" "" "" deny
run "link with ref" "supabase link --project-ref abcd" "" "" runs
run "push, nothing linked" "supabase db push" "" "" ask
run "push, production not named" "supabase db push" stg1 "" ask
run "push, staging" "supabase db push" stg1 prd1 runs
run "push, production" "supabase db push" prd1 prd1 ask
run "push --local" "supabase db push --local" prd1 prd1 runs
run "push --db-url" "supabase db push --db-url postgres://x" stg1 prd1 ask
run "deploy to production by flag" "supabase functions deploy f --project-ref prd1" stg1 prd1 ask
run "deploy to staging by flag" "supabase functions deploy f --project-ref stg1" prd1 prd1 runs
run "migration up, local" "supabase migration up" prd1 prd1 runs
run "migration up --linked, production" "supabase migration up --linked" prd1 prd1 ask
run "secrets set, production" "supabase secrets set A=1" prd1 prd1 ask
run "migration repair, production" "supabase migration repair --status applied 1" prd1 prd1 ask
run "db diff (read only)" "supabase db diff --linked" prd1 prd1 runs
run "push inside a longer command" "supabase db push && echo done" prd1 prd1 ask
run "remote reset --remote" "supabase db reset --remote" "" "" deny
run "remote reset --remote=ref" "supabase db reset --remote=stg1" "" "" deny
run "push --remote=production" "supabase db push --remote=prd1" stg1 prd1 ask
run "push --remote=staging" "supabase db push --remote=stg1" prd1 prd1 runs
run "push --remote=url" "supabase db push --remote=postgres://x" stg1 prd1 ask
run "push --remote, linked production" "supabase db push --remote" prd1 prd1 ask
run "db query --remote, production" "supabase db query --remote 'delete from t'" prd1 prd1 ask
run "db query, local" "supabase db query 'select 1'" prd1 prd1 runs
run "migration down --remote, production" "supabase migration down --remote" prd1 prd1 ask
run "gen types --remote (read only)" "supabase gen types --remote=prd1" prd1 prd1 runs
rm -rf "$T"; exit $fail
