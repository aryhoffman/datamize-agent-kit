#!/usr/bin/env bash
# Tests for lint-edited-file.sh. Run: bash hooks/test-lint-edited-file.sh
H="$(cd "$(dirname "$0")" && pwd)/lint-edited-file.sh"; T=$(mktemp -d); fail=0
mkdir -p "$T/app/src" "$T/app/node_modules/.bin" "$T/bare/src"
echo '{}' > "$T/app/package.json"; echo '{}' > "$T/bare/package.json"; : > "$T/app/eslint.config.js"
# Stand-in eslint: fails on a file containing BAD, crashes on CRASH.
cat > "$T/app/node_modules/.bin/eslint" <<'X'
#!/usr/bin/env bash
f="${@: -1}"
grep -q CRASH "$f" && { echo "config broke"; exit 2; }
grep -q BAD "$f" && { echo "$f: 1:1 error no-bad"; exit 1; }
exit 0
X
chmod +x "$T/app/node_modules/.bin/eslint"
run(){ mkdir -p "$(dirname "$T/$2")"; echo "$3" > "$T/$2"
  err=$(printf '{"tool_name":"Edit","tool_input":{"file_path":"%s"}}' "$T/$2" | bash "$H" 2>&1 >/dev/null); got=$?
  if [ $got = "$4" ] && { [ "$4" = 0 ] || [[ $err == *no-bad* ]]; }; then echo "ok   $1"; else echo "FAIL $1: exit $got, expected $4: $err"; fail=1; fi; }
run "lint error is sent back" app/src/a.ts BAD 2
run "clean file" app/src/b.tsx fine 0
run "not code" app/src/c.md BAD 0
run "broken lint setup stays quiet" app/src/d.ts CRASH 0
run "app without eslint" bare/src/a.ts BAD 0
rm -r "$T"; exit $fail
