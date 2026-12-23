#!/usr/bin/env bash
# Datamize kit: stops Supabase CLI commands that could wipe or change a remote database by accident.
# Claude Code runs this before every Bash command (PreToolUse). It reads the tool call as JSON on stdin.
#
# Blocks:  `supabase db reset --linked|--db-url` (wipes a remote database)
#          `supabase link` without --project-ref
# Asks:    remote writes (db push, migration repair, migration up --linked, functions deploy,
#          secrets set|unset, config push) when the target is production or can't be told.
# Allows:  everything else, including the same writes to a known non-production project.
#
# The app names its production project once, in supabase/production-project-ref (one line: the ref).
# The linked project is the one the Supabase CLI records in supabase/.temp/project-ref.

input=$(cat)
case "$input" in *supabase*) ;; *) exit 0 ;; esac

decide() {
  reason=$(printf '%s' "$2" | sed 's/\\/\\\\/g; s/"/\\"/g')
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"%s","permissionDecisionReason":"%s"}}\n' "$1" "$reason"
  exit 0
}
has() { printf '%s' "$input" | grep -Eq -- "$1"; }

# 1. Never reset a remote database.
if has 'supabase[^"]*db reset' && has '--(linked|db-url)'; then
  decide deny "Datamize kit: 'supabase db reset' on a remote database deletes all its data. Reset only the local database (supabase db reset, no --linked or --db-url)."
fi

# 2. Always link to an explicit project.
if has 'supabase[^"]*[[:space:]]link([[:space:]"]|$)' && ! has '--project-ref'; then
  decide deny "Datamize kit: link to an explicit project: supabase link --project-ref <ref>."
fi

# 3. Remote writes: ask when the target is production or unknown.
if has 'supabase[^"]*(db push|migration repair|functions deploy|secrets (set|unset)|config push)' \
   || { has 'supabase[^"]*migration up' && has '--linked'; }; then
  has '--local' && exit 0

  dir="${CLAUDE_PROJECT_DIR:-$PWD}"
  prod=$( { tr -d '[:space:]' < "$dir/supabase/production-project-ref"; } 2>/dev/null )
  linked=$( { tr -d '[:space:]' < "$dir/supabase/.temp/project-ref"; } 2>/dev/null )
  target=$(printf '%s' "$input" | grep -Eo -- '--project-ref[= ]+[a-z0-9]+' | head -1 | sed -E 's/--project-ref[= ]+//')
  [ -z "$target" ] && target="$linked"

  if has '--db-url'; then
    decide ask "Datamize kit: this writes to the database at --db-url. Confirm it is not production, or that production is intended."
  elif [ -z "$target" ]; then
    decide ask "Datamize kit: no linked Supabase project is recorded, so the target can't be checked. Confirm the target before running."
  elif [ -z "$prod" ]; then
    decide ask "Datamize kit: this writes to project $target, and the app hasn't named its production project (add supabase/production-project-ref). Confirm the target."
  elif [ "$target" = "$prod" ]; then
    decide ask "Datamize kit: this writes to the PRODUCTION project ($target). Run it only if production is intended."
  fi
fi
exit 0
