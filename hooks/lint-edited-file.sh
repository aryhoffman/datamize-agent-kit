#!/usr/bin/env bash
# Datamize kit: lints the file that was just edited, and hands any errors straight back to the agent.
# Claude Code runs this after Edit and Write (PostToolUse). Exit 2 shows what is on stderr to Claude.
#
# Does nothing unless the file is JavaScript or TypeScript and its app has ESLint installed.
# A lint setup that is itself broken is left to the preflight, which reports it.

file=$(cat | tr '\n' ' ' | grep -Eo '(^|[^\\])"file_path"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed -E 's/.*"([^"]*)"$/\1/')
case "$file" in *.ts|*.tsx|*.js|*.jsx|*.mjs|*.cjs) ;; *) exit 0 ;; esac
[ -f "$file" ] || exit 0

# The app's folder: the nearest one above the file with a package.json.
dir=$(dirname "$file")
while [ ! -f "$dir/package.json" ]; do
  [ "$dir" = / ] || [ "$dir" = . ] && exit 0
  dir=$(dirname "$dir")
done
cd "$dir" || exit 0
[ -x node_modules/.bin/eslint ] || exit 0

# Without this flag, a file the config ignores counts as a warning. Only flat config accepts it.
flags=()
ls eslint.config.* >/dev/null 2>&1 && flags=(--no-warn-ignored)

out=$(node_modules/.bin/eslint ${flags[@]+"${flags[@]}"} "$file" 2>&1)
if [ $? -eq 1 ]; then
  printf 'Datamize kit: lint errors in the file you just edited. Fix them before going on.\n%s\n' "$out" | head -40 >&2
  exit 2
fi
exit 0
