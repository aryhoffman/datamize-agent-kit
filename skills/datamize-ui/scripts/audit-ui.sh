#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR="${1:-src}"

if [ ! -d "$TARGET_DIR" ]; then
  echo "Directory '$TARGET_DIR' not found; skipping UI audit."
  exit 0
fi

echo "==> Checking for hardcoded hex colors in $TARGET_DIR"
grep -rnE '#[0-9a-fA-F]{3,8}\b' "$TARGET_DIR" --exclude-dir={node_modules,.next,dist,build} || true

echo "==> Checking for arbitrary px values in $TARGET_DIR"
grep -rnE '\[[0-9]+px\]' "$TARGET_DIR" --exclude-dir={node_modules,.next,dist,build} || true

