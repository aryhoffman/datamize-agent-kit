#!/usr/bin/env bash
# Datamize kit: before the agent stops, typechecks changed TypeScript and looks for leftover temporary files.
# Claude Code runs this when the agent finishes (Stop). Exit 2 sends what is on stderr back and keeps it going.
# It does that once: on the next stop (stop_hook_active) it lets the agent finish.

input=$(cat)
printf '%s' "$input" | grep -Eq '"stop_hook_active"[[:space:]]*:[[:space:]]*true' && exit 0
cd "${CLAUDE_PROJECT_DIR:-$PWD}" || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

new=$(git ls-files --others --exclude-standard -- . 2>/dev/null)
changed=$({ git diff --name-only --relative HEAD -- . 2>/dev/null; printf '%s\n' "$new"; })
problems=

temp=$(printf '%s\n' "$new" | grep -E '(^|/)(tmp|temp|scratch|debug)[-_.][^/]*$|\.(tmp|temp|bak|orig|rej|log)$|~$')
if [ -n "$temp" ]; then
  problems="Temporary files are left uncommitted. Delete the ones you made; tell the user about any you didn't:
$temp"
fi

if printf '%s\n' "$changed" | grep -Eq '\.(ts|tsx)$' && [ -f package.json ] && [ -d node_modules ]; then
  check=
  if node -e "process.exit(require('./package.json').scripts?.typecheck ? 0 : 1)" 2>/dev/null; then
    check="npm run --silent typecheck"
  elif [ -f tsconfig.json ] && ! grep -q '"references"' tsconfig.json; then
    check="npx --no-install tsc --noEmit"
  fi
  if [ -n "$check" ] && ! out=$($check 2>&1); then
    problems="$problems
The typecheck fails. Fix what your change caused; if an error was there before, tell the user and leave it.
$(printf '%s\n' "$out" | head -30)"
  fi
fi

[ -z "$problems" ] && exit 0
printf 'Datamize kit, before you finish:\n%s\n' "$problems" >&2
exit 2
