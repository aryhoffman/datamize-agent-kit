#!/usr/bin/env bash
# Tests for guard-destructive.sh. Run: bash hooks/test-guard-destructive.sh  (needs python3)
H="$(cd "$(dirname "$0")" && pwd)/guard-destructive.sh"; fail=0
check(){ out=$(printf '%s' "$2" | bash "$H" 2>&1)
  got=$( [ -z "$out" ] && echo runs || printf '%s' "$out" | python3 -c 'import json,sys;print(json.load(sys.stdin)["hookSpecificOutput"]["permissionDecision"])' 2>&1)
  if [ "$got" = "$3" ]; then echo "ok   $1"; else echo "FAIL $1: got $got, expected $3"; fail=1; fi; }
cmd(){ check "$1" "$(python3 -c 'import json,sys;print(json.dumps({"tool_name":"Bash","tool_input":{"command":sys.argv[1]}}))' "$1")" "$2"; }
file(){ check "$1 $2" "$(python3 -c 'import json,sys;print(json.dumps({"tool_name":sys.argv[1],"tool_input":{sys.argv[2]:sys.argv[3]}}))' "$1" "${4:-file_path}" "$2")" "$3"; }

cmd 'rm -rf build' deny
cmd 'rm -fr build' deny
cmd 'rm -r -f build' deny
cmd 'rm --recursive --force build' deny
cmd 'cd app && sudo rm -Rf dist' deny
cmd '/bin/rm -rf dist' deny
cmd 'find . -name x | xargs rm -rf' deny
cmd 'find . -name x -exec rm -rf {} +' deny
cmd "bash -c 'rm -rf dist'" deny
cmd $'echo start\nrm -rf dist' deny
cmd 'rm notes.tmp' runs
cmd 'rm -f notes.tmp' runs
cmd 'rm -r empty-folder' runs
cmd 'git commit -m "docs: explain why rm -rf is blocked"' runs
cmd 'grep -rf patterns.txt src' runs

cmd 'git push --force' deny
cmd 'git push -f origin main' deny
cmd 'git push -uf origin x' deny
cmd 'git push --force-with-lease' deny
cmd 'git push origin +main' deny
cmd 'git -C ../app push --force' deny
cmd 'git push -u origin fix-form' runs
cmd 'git push origin main && rm -f x' runs
cmd 'git fetch --force' runs

cmd 'psql "$DB" -c "DROP TABLE orders"' deny
cmd 'supabase db query "drop table orders"' deny
cmd 'echo "drop table orders" | psql' deny
cmd 'grep -ri "drop table" supabase/migrations' runs
cmd 'git commit -m "feat: drop table of contents"' runs

cmd 'cat .env' deny
cmd 'head -5 app/.env.production' deny
cmd 'grep KEY .env' deny
cmd 'source .env' deny
cmd 'cp .env /tmp/x' deny
cmd 'echo A=1 >> .env' deny
cmd 'cat ~/.ssh/id_rsa' deny
cmd 'cat .env.example' runs
cmd 'cat .env.local' runs
cmd 'ls -la .env' runs
cmd 'echo ".env" >> .gitignore' runs
cmd 'grep .env .gitignore' runs
cmd 'git check-ignore .env' runs

file Read /app/.env deny
file Edit /app/.env.staging deny
file Write /app/supabase/functions/.env deny
file Read /app/certs/server.pem deny
file Read /app/secrets/token.txt deny
file Read /app/service-account-prod.json deny
file Grep /app/.env deny path
file Read /app/.env.example runs
file Edit /app/.env.local runs
file Read /app/.env.test runs
file Read /app/src/env.ts runs
file Read /app/.envrc.md runs
file Grep /app/src runs path
check "text that only mentions .env" '{"tool_name":"Write","tool_input":{"file_path":"/app/README.md","content":"\"file_path\": \"/app/.env\" and rm -rf /"}}' runs
exit $fail
