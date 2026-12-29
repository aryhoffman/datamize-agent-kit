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
#   advisors    supabase db advisors --level warn --fail-on error, against the local stack
#               (warnings are shown so RLS/auth/unindexed-FK issues are visible; only errors fail)
#   db types    npm run gen:types, if the app has it: fails if the generated types were out of date
#   build       npm run build (skipped if the app has none)
#   ui audit    the kit's audit-ui.sh on the lines this branch adds (Tailwind apps with a src folder)
#   browser     npm run test:e2e (Playwright), if the app has it
#
# Database steps use the app's own Supabase CLI (node_modules/.bin/supabase) when it has one, else the one on PATH,
# so they talk to a local stack started with the same version.
#
# PREFLIGHT_SUPABASE=<command or path> names the Supabase CLI to use instead, for an app whose stack is started with another one.
# SUPABASE_STACK=<id> (the CLI's own setting) uses a stack started on another git branch: see `supabase status`.
#
# PREFLIGHT_SKIP_DB=1 skips the database steps, PREFLIGHT_SKIP_E2E=1 the browser tests (say so in the report).
# PREFLIGHT_BASE=<ref> is what the UI audit compares with (default: origin's default branch, else main).
# PREFLIGHT_UI_DIR=<folder> is the folder the UI audit reads (default: src).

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
# Fingerprint of the working tree's changes (tracked edits + untracked files), to spot what a command changed.
tree_state() { { git diff HEAD 2>/dev/null; git ls-files -o --exclude-standard -z 2>/dev/null | xargs -0 sha1sum 2>/dev/null; } | sha1sum; }
types_current() { # regenerate the database types; fail if that changed any file
  local before; before=$(tree_state)
  npm run --silent gen:types || return 1
  if [ "$(tree_state)" != "$before" ]; then
    echo "preflight: the generated database types were out of date, or gen:types doesn't format its output the way the file is formatted."
    echo "preflight: the file is regenerated now: review the diff and commit it. (A rerun passes because the file is now current.)"
    return 1
  fi
}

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
if [ -n "${PREFLIGHT_SUPABASE:-}" ]; then SB=$PREFLIGHT_SUPABASE; elif [ -x node_modules/.bin/supabase ]; then SB=node_modules/.bin/supabase; else SB=supabase; fi
if ls supabase/tests/*.sql >/dev/null 2>&1 || [ -d supabase/migrations ]; then
  if [ "${PREFLIGHT_SKIP_DB:-0}" = 1 ]; then
    skip "db tests" "PREFLIGHT_SKIP_DB=1"; skip "db advisors" "PREFLIGHT_SKIP_DB=1"; skip "db types" "PREFLIGHT_SKIP_DB=1"
  elif ! command -v "$SB" >/dev/null 2>&1; then
    echo; echo "preflight: the supabase CLI isn't installed, so the database steps can't run."
    failed+=("db (no supabase CLI)")
  else
    echo; echo "preflight: using Supabase CLI $SB ($("$SB" --version 2>/dev/null | head -1))"
    if ! "$SB" status >/dev/null 2>&1; then
      echo "preflight: '$SB status' can't reach a local stack. Start it with '$SB start' (the same CLI), or set PREFLIGHT_SKIP_DB=1 and say so."
      echo "preflight: if it runs on another git branch, set SUPABASE_STACK to its id. '$SB status' said:"; "$SB" status 2>&1 | tail -3 | cut -c1-600
      failed+=("db (local stack not reachable)")
    else
      if ls supabase/tests/*.sql >/dev/null 2>&1; then step "db tests" "$SB" test db; else skip "db tests" "no supabase/tests/*.sql"; fi
      step "db advisors" "$SB" db advisors --type all --level warn --fail-on error
      if has_script gen:types; then step "db types" types_current; else skip "db types" "no gen:types script"; fi
    fi
  fi
else
  skip database "no supabase folder"
fi

# Build
if has_script build; then step build npm run build; else skip build "no build script"; fi

# UI audit: only what this branch adds, so an older app's existing problems don't fail new work
kit_skills="$(cd "$(dirname "$0")/../.." && pwd)"
ui_dir="${PREFLIGHT_UI_DIR:-src}"
if [ -d "$ui_dir" ] && grep -q '"tailwindcss"' package.json; then
  base="${PREFLIGHT_BASE:-$(git symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)}"
  step "ui audit" bash "$kit_skills/datamize-ui/scripts/audit-ui.sh" "$ui_dir" --since="${base:-main}"
else
  skip "ui audit" "no $ui_dir folder, or not a Tailwind app"
fi

# Browser tests
if [ "${PREFLIGHT_SKIP_E2E:-0}" = 1 ]; then skip "browser tests" "PREFLIGHT_SKIP_E2E=1"
elif has_script test:e2e; then step "browser tests" npm run test:e2e
else skip "browser tests" "no test:e2e script: see datamize-testing, Browser tests"; fi

echo; echo "==== preflight summary ===="
for p in "${passed[@]:-}"; do [ -n "$p" ] && echo "PASS  $p"; done
for s in "${skipped[@]:-}"; do [ -n "$s" ] && echo "SKIP  $s"; done
for f in "${failed[@]:-}"; do [ -n "$f" ] && echo "FAIL  $f"; done
[ ${#failed[@]} -eq 0 ]
