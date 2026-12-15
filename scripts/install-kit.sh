#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KIT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
TARGET_DIR="${1:-$HOME/.claude/skills}"

mkdir -p "$TARGET_DIR"

for skill_dir in "$KIT_ROOT/skills/"*; do
  [ -d "$skill_dir" ] || continue
  skill_name="$(basename "$skill_dir")"
  dest="$TARGET_DIR/$skill_name"
  rm -rf "$dest"
  ln -s "$skill_dir" "$dest"
  echo "Linked $skill_name ->$dest"
done
