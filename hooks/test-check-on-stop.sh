#!/usr/bin/env bash
# Tests for check-on-stop.sh. Run: bash hooks/test-check-on-stop.sh  (needs git, node, npm)
H="$(cd "$(dirname "$0")" && pwd)/check-on-stop.sh"; fail=0
new(){ T=$(mktemp -d); mkdir -p "$T/src" "$T/node_modules"
  printf '{"scripts":{"typecheck":"node check.js"}}' > "$T/package.json"
  echo 'const fs=require("fs");if(fs.readFileSync("src/a.ts","utf8").includes("BAD")){console.log("TS2322 wrong type");process.exit(1)}' > "$T/check.js"
  echo ok > "$T/src/a.ts"; echo node_modules > "$T/.gitignore"
  git -C "$T" init -q; git -C "$T" add -A; git -C "$T" -c user.email=t@t -c user.name=t commit -qm init; }
run(){ err=$(printf '{"stop_hook_active":%s}' "${4:-false}" | CLAUDE_PROJECT_DIR="$T" bash "$H" 2>&1 >/dev/null); got=$?
  if [ $got = "$2" ] && [[ $err == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: exit $got, expected $2 with '$3': $err"; fail=1; fi; rm -r "$T"; }
new; run "clean tree" 0 ""
new; echo BAD > "$T/src/a.ts"; run "type error in a change" 2 TS2322
new; echo fine > "$T/src/a.ts"; run "good change" 0 ""
new; echo BAD > "$T/src/a.ts"; git -C "$T" -c user.email=t@t -c user.name=t commit -qam x; run "no code changes, so no typecheck" 0 ""
new; echo x > "$T/notes.tmp"; run "leftover temp file" 2 notes.tmp
new; echo x > "$T/src/a.ts.bak"; run "leftover backup" 2 a.ts.bak
new; echo x > "$T/src/new.md"; run "ordinary new file" 0 ""
new; echo x > "$T/notes.tmp"; run "only reminds once" 0 "" true
T=$(mktemp -d); run "not a git folder" 0 ""
exit $fail
