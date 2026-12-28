#!/usr/bin/env bash
# Datamize kit: blocks destructive shell commands and access to secret files.
# Claude Code runs this before Bash, Read, Edit, Write, NotebookEdit and Grep (PreToolUse). It reads the tool call as JSON on stdin.
#
# Blocks:  rm with both recursive and force flags
#          git push with --force, --force-with-lease, -f or a +branch
#          DROP TABLE in a command that runs a database tool
#          reading, copying or changing a secret file: .env and .env.*, private keys, .netrc, .pgpass,
#          credentials.json, service-account*.json, anything in secrets/
# Allows:  .env.example, .env.sample, .env.template, and the local ones: .env.local, .env.test, .env.test.local
#
# It reads the command's text, so it catches mistakes, not a determined attempt: a script that
# deletes or reads a file itself is not seen.

input=$(cat)

deny() {
  printf '{"hookSpecificOutput":{"hookEventName":"PreToolUse","permissionDecision":"deny","permissionDecisionReason":"Datamize kit: %s If it is really needed, ask the user to run it."}}\n' "$1"
  exit 0
}

# A JSON string value by key. Quotes inside strings are escaped (\"), so this matches only real keys.
value() {
  printf '%s' "$input" | tr '\n' ' ' | grep -Eo "(^|[^\\\\])\"$1\"[[:space:]]*:[[:space:]]*\"(\\\\.|[^\"\\\\])*\"" | head -1 |
    sed -E "s/^.*\"$1\"[[:space:]]*:[[:space:]]*\"//; s/\"$//"
}

is_secret() {
  local path=$1 name=${1##*/}
  case "$name" in
    .env.example|.env.sample|.env.template|.env.local|.env.test|.env.test.local) return 1 ;;
    .env|.env.*|.netrc|.pgpass|id_rsa|id_ed25519|id_ecdsa|*.pem|*.key|credentials.json|service-account*.json|service_account*.json) return 0 ;;
  esac
  case "/$path" in */secrets/?*|*/.secrets/?*) return 0 ;; esac
  return 1
}
SECRET="this is a secret file (keys and passwords stay with the user; .env.example and .env.local are readable)."

tool=$(value tool_name)
if [ "$tool" != Bash ]; then
  for key in file_path notebook_path path glob; do
    p=$(value "$key")
    [ -n "$p" ] && is_secret "$p" && deny "$SECRET"
  done
  exit 0
fi

command=$(value command)
[ -n "$command" ] || exit 0
# Undo the JSON escapes: new lines split commands, escaped quotes become plain ones.
command=$(printf '%s' "$command" | awk '{gsub(/\\n/, "\n"); gsub(/\\t/, " "); gsub(/\\"/, "\""); gsub(/\\\\/, "\\"); print}')

lower=$(printf '%s' "$command" | tr '[:upper:]' '[:lower:]')
if printf '%s' "$lower" | grep -Eq 'drop[[:space:]]+table' &&
   printf '%s' "$lower" | grep -Eq '(^|[;&|(]|npx )[[:space:]]*(psql|supabase|mysql|mariadb|sqlite3|docker)([[:space:]]|$)'; then
  deny "DROP TABLE deletes a table and its data. Write a reviewed migration instead."
fi

# One command per line, including what bash -c and find -exec run.
parts=$(printf '%s\n' "$command" |
  sed -E "s/(^|[[:space:]])(ba|z)?sh[[:space:]]+-[a-z]*c[[:space:]]+[\"']/;/g; s/[[:space:]]-exec(dir)?[[:space:]]/;/g" |
  awk '{gsub(/&&|\|\||;|\||\$\(|[()`&]/, "\n"); print}')

set -f
while IFS= read -r part; do
  # Redirects to or from a secret file.
  for target in $(printf '%s' "$part" | grep -Eo '[<>]+[[:space:]]*[^[:space:]<>]+' | sed -E "s/^[<>]+[[:space:]]*//; s/[\"']//g"); do
    is_secret "$target" && deny "$SECRET"
  done

  set -- $(printf '%s' "$part" | sed -E "s/[\"']//g")
  # Skip what comes before the command itself.
  while [ $# -gt 0 ]; do
    case "$1" in
      sudo|command|nohup|time|env|npx|then|do|else|'{'|[A-Za-z_]*=*) shift ;;
      xargs) shift; while [ $# -gt 0 ] && [[ $1 == -* ]]; do shift; done ;;
      *) break ;;
    esac
  done
  [ $# -gt 0 ] || continue
  name=${1##*/}; shift

  case "$name" in
    rm)
      recursive=; force=
      for a in "$@"; do
        case "$a" in
          --recursive) recursive=1 ;;
          --force) force=1 ;;
          --*) ;;
          -*) [[ $a == *[rR]* ]] && recursive=1; [[ $a == *f* ]] && force=1 ;;
        esac
      done
      [ -n "$recursive" ] && [ -n "$force" ] &&
        deny "rm -rf deletes without asking and cannot be undone. Delete the files you mean by name, without -f." ;;
    git)
      while [ $# -gt 0 ]; do case "$1" in -C|-c) shift 2 ;; -*) shift ;; *) break ;; esac; done
      if [ "${1:-}" = push ]; then
        for a in "$@"; do
          case "$a" in
            --force|--force=*|--force-with-lease*|+*) deny "a force push can erase other people's commits." ;;
            --*) ;;
            -*f*) deny "a force push can erase other people's commits." ;;
          esac
        done
      fi ;;
    grep|rg)
      seen_pattern=
      for a in "$@"; do
        [[ $a == -* ]] && continue
        [ -z "$seen_pattern" ] && { seen_pattern=1; continue; }
        is_secret "$a" && deny "$SECRET"
      done ;;
    cat|head|tail|less|more|sed|awk|cp|mv|source|.|base64|xxd|od|strings|tee|nl|cut|sort|diff|vim|nano)
      for a in "$@"; do
        [[ $a == -* ]] && continue
        is_secret "$a" && deny "$SECRET"
      done ;;
  esac
done <<< "$parts"
exit 0
