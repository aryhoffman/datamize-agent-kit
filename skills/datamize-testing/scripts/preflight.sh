#!/usr/bin/env bash
# Datamize preflight: run before reporting any code change as done.
# Run it from the app's root folder: bash <kit>/skills/datamize-testing/scripts/preflight.sh
#
# Uses the app's own package.json scripts when they exist, so it works in any app.
# Runs every step even after a failure, then prints a summary. Exits 1 if any step failed.
#
#   typecheck   npm run typecheck, else npx tsc --noEmit
#   lint        npm run lint (skipped if the app has none)
#   unit tests  npm test and npm run test:unit (each only if the app has it)
#   db tests    supabase test db, if supabase/tests/ has .sql files (needs the local stack running)
#   advisors    supabase db advisors --fail-on error, against the local stack
#   build       npm run build (skipped if the app has none)
#
# PREFLIGHT_SKIP_DB=1 skips the two database steps (say so in the report when you use it).

set -uo pipefail
[ -f package.json ] || { echo "preflight: run this from the app's root folder (no package.json here)"; exit 1; }

passed=(); failed=(); skipped=()
has_script() { node -e "process.exit(require('./package.json').scripts?.['$1'] ? 0 : 1)" 2>/dev/null; }
step() { # step <name> <command...>
  local name=$1; shift
  echo; echo "==> $name: $*"
  if "$@"; then passed+=("$name"); else failed+=("$name"); fi
}
skip() { echo; echo "==> $1: skipped ($2)"; skipped+=("$1 ($2)"); }

# Typecheck
if has_script typecheck; then
  step typecheck npm run typecheck
elif [ -f tsconfig.json ]; then
  if grep -q '"references"' tsconfig.json && grep -Eq '"files"[[:space:]]*:[[:space:]]*\[[[:space:]]*\]' tsconfig.json; then
    echo "preflight: tsconfig.json only lists project references, so 'tsc --noEmit' would check nothing. Add a \"typecheck\" script to package.json."
    failed+=("typecheck (no typecheck script)")
  else
    step typecheck npx tsc --noEmit
  fi
else
  skip typecheck "no TypeScript"
fi

# Lint
if has_script lint; then step lint npm run lint; else skip lint "no lint script"; fi

# Unit tests
ran_tests=0
for s in test test:unit; do
  if has_script "$s"; then step "$s" npm run "$s"; ran_tests=1; fi
done
[ $ran_tests = 1 ] || skip "unit tests" "no test or test:unit script"

# Database
if ls supabase/tests/*.sql >/dev/null 2>&1 || [ -d supabase/migrations ]; then
  if [ "${PREFLIGHT_SKIP_DB:-0}" = 1 ]; then
    skip "db tests" "PREFLIGHT_SKIP_DB=1"; skip "db advisors" "PREFLIGHT_SKIP_DB=1"
  elif ! command -v supabase >/dev/null 2>&1; then
    echo; echo "preflight: the supabase CLI isn't installed, so the database steps can't run."
    failed+=("db (no supabase CLI)")
  elif ! supabase status >/dev/null 2>&1; then
    echo; echo "preflight: the local Supabase stack isn't running. Start it with 'supabase start', or set PREFLIGHT_SKIP_DB=1 and say so."
    failed+=("db (local stack not running)")
  else
    if ls supabase/tests/*.sql >/dev/null 2>&1; then step "db tests" supabase test db; else skip "db tests" "no supabase/tests/*.sql"; fi
    step "db advisors" supabase db advisors --type all --level error --fail-on error
  fi
else
  skip database "no supabase folder"
fi

# Build
if has_script build; then step build npm run build; else skip build "no build script"; fi

echo; echo "==== preflight summary ===="
for p in "${passed[@]:-}"; do [ -n "$p" ] && echo "PASS  $p"; done
for s in "${skipped[@]:-}"; do [ -n "$s" ] && echo "SKIP  $s"; done
for f in "${failed[@]:-}"; do [ -n "$f" ] && echo "FAIL  $f"; done
[ ${#failed[@]} -eq 0 ]
