#!/usr/bin/env bash
# ──────────────────────────────────────────────────────────────
# Datamize UI audit — static checks that enforce the UI skill rules.
# Run from the app root:  bash path/to/audit-ui.sh [src-dir] [--since=<git ref>]
#
# --since=<ref>  report only lines added since the branch left <ref> (committed or not, new files
#                included), so problems the app already had don't fail new work.
#
# Exit 0  = clean
# Exit 1  = violations found (details on stdout)
# Exit 2  = src dir not found, or a wrong option or git ref (nothing checked)
# ──────────────────────────────────────────────────────────────
set -euo pipefail

TARGET_DIR=src
SINCE=""
for arg in "$@"; do
  case "$arg" in
    --since=?*) SINCE="${arg#--since=}" ;;
    --*) echo "audit-ui: unknown option '$arg'"; exit 2 ;;
    *) TARGET_DIR="$arg" ;;
  esac
done
TARGET_DIR="${TARGET_DIR#./}"; TARGET_DIR="${TARGET_DIR%/}"
FAIL=0

if [ ! -d "$TARGET_DIR" ]; then
  echo "⚠  Directory '$TARGET_DIR' not found; skipping UI audit."
  exit 2
fi

# With --since, ADDED lists every added line as "path:line:".
ADDED=""
if [ -n "$SINCE" ]; then
  if ! BASE=$(git merge-base "$SINCE" HEAD 2>/dev/null); then
    echo "audit-ui: '$SINCE' is not a git ref this branch shares history with; nothing checked."
    exit 2
  fi
  ADDED=$(mktemp)
  trap 'rm -f "$ADDED"' EXIT
  git -c core.quotepath=off diff --no-ext-diff --no-color --src-prefix=a/ --dst-prefix=b/ -U0 --relative "$BASE" -- "$TARGET_DIR" | awk '
    /^\+\+\+ / { file = substr($0, 7); sub(/\t$/, "", file) }
    /^@@ / { split($3, r, ","); start = substr(r[1], 2); n = (r[2] == "" ? 1 : r[2])
             for (i = 0; i < n; i++) print file ":" start + i ":" }' > "$ADDED"
  git -c core.quotepath=off ls-files -o --exclude-standard -- "$TARGET_DIR" | while IFS= read -r f; do
    awk -v f="$f" '{ print f ":" NR ":" }' "$f"
  done >> "$ADDED"
  echo "Checking only lines added since $SINCE ($(git rev-parse --short "$BASE"))."
fi
# Keeps the hits ("path:line:text") that are on added lines; keeps all of them without --since.
only_new() {
  if [ -z "$SINCE" ] || [ -z "$1" ]; then printf '%s' "$1"; return; fi
  printf '%s\n' "$1" | awk -v list="$ADDED" '
    BEGIN { while ((getline line < list) > 0) added[line] = 1 }
    match($0, /:[0-9]+:/) { if (substr($0, 1, RSTART + RLENGTH - 1) in added) print }'
}

EXCLUDE="--exclude-dir=node_modules --exclude-dir=.next --exclude-dir=dist --exclude-dir=build --exclude-dir=coverage --exclude-dir=.git"
# Also skip config/tailwind/postcss files where raw values are expected
EXCLUDE_FILES="--exclude=tailwind.config.* --exclude=postcss.config.* --exclude=*.config.js --exclude=*.config.ts --exclude=*.config.mjs --exclude=globals.css --exclude=index.css"

# ── 1. Hardcoded hex colours ────────────────────────────────
# Rule: tokens.md — "Theme tokens only; no raw colours."
# Allowed: theme files (globals.css, tailwind config) and comments.
echo "==> [tokens] Checking for hardcoded hex colours"
HEX_HITS=$(grep -rnE '#[0-9a-fA-F]{3,8}\b' "$TARGET_DIR" $EXCLUDE $EXCLUDE_FILES \
  --include='*.tsx' --include='*.ts' --include='*.jsx' --include='*.js' \
  | grep -vE '^\s*//' | grep -vE '^\s*\*' | grep -vE 'eslint-disable' || true)
HEX_HITS=$(only_new "$HEX_HITS")
if [ -n "$HEX_HITS" ]; then
  echo "FAIL: Hardcoded hex colours found in components (use theme tokens):"
  echo "$HEX_HITS"
  FAIL=1
else
  echo "  ✓ No hardcoded hex colours"
fi

# ── 2. Arbitrary pixel values ───────────────────────────────
# Rule: tokens.md — "Use only these steps; no one-off pixel values."
echo "==> [tokens] Checking for arbitrary Tailwind px values"
PX_HITS=$(grep -rnE '\[[0-9]+px\]' "$TARGET_DIR" $EXCLUDE $EXCLUDE_FILES \
  --include='*.tsx' --include='*.ts' --include='*.jsx' --include='*.js' || true)
PX_HITS=$(only_new "$PX_HITS")
if [ -n "$PX_HITS" ]; then
  echo "FAIL: Arbitrary pixel values found (use spacing tokens):"
  echo "$PX_HITS"
  FAIL=1
else
  echo "  ✓ No arbitrary pixel values"
fi

# ── 3. Dark mode classes in apps that don't have it ─────────
# Rule: foundations.md — "do not write dark: classes for an app without a dark theme"
# This check is a heuristic: flag dark: usage in component files. Apps with a
# dark theme can set DATAMIZE_DARK_MODE=1 to skip this check.
if [ "${DATAMIZE_DARK_MODE:-0}" != "1" ]; then
  echo "==> [foundations] Checking for dark: classes (dark mode is off)"
  DARK_HITS=$(grep -rnE '\bdark:' "$TARGET_DIR" $EXCLUDE $EXCLUDE_FILES \
    --include='*.tsx' --include='*.ts' --include='*.jsx' --include='*.js' || true)
  DARK_HITS=$(only_new "$DARK_HITS")
  if [ -n "$DARK_HITS" ]; then
    echo "FAIL: dark: classes found but dark mode is off for this app:"
    echo "$DARK_HITS"
    FAIL=1
  else
    echo "  ✓ No dark: classes"
  fi
else
  echo "==> [foundations] Dark mode is on (DATAMIZE_DARK_MODE=1); skipping dark: check"
fi

# ── 4. Raw HTML elements instead of component library ───────
# Rule: accessibility.md / SKILL.md — "Use the component library's components,
# never raw elements or divs for controls."
echo "==> [accessibility] Checking for raw <button> / <input> / <select> / <textarea>"
RAW_HITS=$(grep -rnE '<(button|input|select|textarea)\b' "$TARGET_DIR" $EXCLUDE $EXCLUDE_FILES \
  --include='*.tsx' --include='*.jsx' \
  | grep -vE '^\s*//' | grep -vE '^\s*\*' \
  | grep -vE 'eslint-disable' || true)
RAW_HITS=$(only_new "$RAW_HITS")
if [ -n "$RAW_HITS" ]; then
  echo "WARN: Raw HTML form elements found — use the component library (Button, Input, Select, Textarea):"
  echo "$RAW_HITS"
  echo "  (This is a warning, not a failure. Some edge cases need raw elements.)"
  # Warn only — set DATAMIZE_STRICT_COMPONENTS=1 to fail on this
  if [ "${DATAMIZE_STRICT_COMPONENTS:-0}" = "1" ]; then
    FAIL=1
  fi
else
  echo "  ✓ No raw HTML form elements"
fi

# ── 5. div with onClick (accessibility anti-pattern) ────────
# Rule: accessibility.md — "div with a click handler is a bug."
echo "==> [accessibility] Checking for div with onClick"
DIV_CLICK=$(grep -rnE '<div[^>]*onClick' "$TARGET_DIR" $EXCLUDE $EXCLUDE_FILES \
  --include='*.tsx' --include='*.jsx' || true)
DIV_CLICK=$(only_new "$DIV_CLICK")
if [ -n "$DIV_CLICK" ]; then
  echo "FAIL: <div onClick> found — use <button> or a component:"
  echo "$DIV_CLICK"
  FAIL=1
else
  echo "  ✓ No div onClick"
fi

# ── 6. Positive tabindex (keyboard trap risk) ───────────────
# Rule: accessibility.md — "No positive tabindex."
echo "==> [accessibility] Checking for positive tabIndex"
TABINDEX_HITS=$(grep -rnE 'tabIndex=["{][1-9]' "$TARGET_DIR" $EXCLUDE $EXCLUDE_FILES \
  --include='*.tsx' --include='*.jsx' || true)
TABINDEX_HITS=$(only_new "$TABINDEX_HITS")
if [ -n "$TABINDEX_HITS" ]; then
  echo "FAIL: Positive tabIndex found (use 0 or -1 only):"
  echo "$TABINDEX_HITS"
  FAIL=1
else
  echo "  ✓ No positive tabIndex"
fi

# ── 7. user-scalable=no (blocks pinch zoom) ─────────────────
# Rule: accessibility.md — "Never block pinch zoom (user-scalable=no)."
echo "==> [accessibility] Checking for user-scalable=no"
ZOOM_HITS=$(grep -rnE 'user-scalable\s*=\s*no' "$TARGET_DIR" $EXCLUDE $EXCLUDE_FILES || true)
ZOOM_HITS=$(only_new "$ZOOM_HITS")
if [ -n "$ZOOM_HITS" ]; then
  echo "FAIL: user-scalable=no blocks pinch zoom:"
  echo "$ZOOM_HITS"
  FAIL=1
else
  echo "  ✓ Pinch zoom not blocked"
fi

# ── 8. Placeholder used as label ─────────────────────────────
# Rule: accessibility.md / forms.md — "placeholders are examples, never labels."
# Heuristic: an input/Input with placeholder but no label nearby. Hard to catch
# perfectly in grep, so we flag fields with placeholder and no visible label prop.
echo "==> [forms] Checking for placeholder without label (heuristic)"
PLACEHOLDER_HITS=$(grep -rnE 'placeholder=' "$TARGET_DIR" $EXCLUDE $EXCLUDE_FILES \
  --include='*.tsx' --include='*.jsx' \
  | grep -viE '(Label|label|FormLabel|FormField|aria-label)' || true)
PLACEHOLDER_HITS=$(only_new "$PLACEHOLDER_HITS")
if [ -n "$PLACEHOLDER_HITS" ]; then
  echo "WARN: Fields with placeholder but no label on the same line (may be false positives):"
  echo "$PLACEHOLDER_HITS"
  echo "  (Check these manually — placeholders must not replace labels.)"
else
  echo "  ✓ No obvious placeholder-as-label"
fi

# ── 9. Icon-only buttons without aria-label ──────────────────
# Rule: accessibility.md / buttons.md — icon-only buttons need aria-label.
echo "==> [accessibility] Checking for icon-only buttons without aria-label"
ICON_BTN=$(grep -rnE '(variant\s*=\s*["\x27]ghost["\x27]|variant\s*=\s*["\x27]icon["\x27]|size\s*=\s*["\x27]icon["\x27])' \
  "$TARGET_DIR" $EXCLUDE $EXCLUDE_FILES --include='*.tsx' --include='*.jsx' \
  | grep -viE 'aria-label' || true)
ICON_BTN=$(only_new "$ICON_BTN")
if [ -n "$ICON_BTN" ]; then
  echo "WARN: Possible icon-only buttons without aria-label:"
  echo "$ICON_BTN"
else
  echo "  ✓ Icon buttons appear labelled"
fi

# ── 10. Inline style attributes ─────────────────────────────
# Rule: tokens.md — styles come from Tailwind classes and theme tokens, not inline.
echo "==> [tokens] Checking for inline style attributes"
STYLE_HITS=$(grep -rnE '\bstyle\s*=\s*\{' "$TARGET_DIR" $EXCLUDE $EXCLUDE_FILES \
  --include='*.tsx' --include='*.jsx' \
  | grep -vE '^\s*//' | grep -vE '^\s*\*' \
  | grep -vE '(tabular-nums|cssText|animation|transform|--chart)' || true)
STYLE_HITS=$(only_new "$STYLE_HITS")
if [ -n "$STYLE_HITS" ]; then
  echo "WARN: Inline style attributes found — use Tailwind classes or theme tokens:"
  echo "$STYLE_HITS"
  echo "  (Exceptions: tabular-nums, dynamic animation values, CSS custom properties.)"
else
  echo "  ✓ No inline styles"
fi

# ── 11. Console.log / debugger left in UI code ───────────────
# Cleanup: should not ship to production.
echo "==> [cleanup] Checking for console.log and debugger"
DEBUG_HITS=$(grep -rnE '\b(console\.(log|debug|info|warn|error)|debugger)\b' "$TARGET_DIR" $EXCLUDE $EXCLUDE_FILES \
  --include='*.tsx' --include='*.ts' --include='*.jsx' --include='*.js' \
  | grep -vE '^\s*//' | grep -vE '^\s*\*' \
  | grep -vE '(logger|Logger|__DEV__|process\.env)' || true)
DEBUG_HITS=$(only_new "$DEBUG_HITS")
if [ -n "$DEBUG_HITS" ]; then
  echo "WARN: console/debugger statements found — remove before committing:"
  echo "$DEBUG_HITS"
else
  echo "  ✓ No console.log or debugger"
fi

# ── 12. z-index outside the token scale ──────────────────────
# Rule: foundations.md — "One scale (10, 50, 60, 70); no other numbers."
echo "==> [foundations] Checking for raw z-index values"
ZINDEX_HITS=$(grep -rnE 'z-\[?[0-9]' "$TARGET_DIR" $EXCLUDE $EXCLUDE_FILES \
  --include='*.tsx' --include='*.jsx' \
  | grep -vE 'z-(10|50|60|70)\b' \
  | grep -vE '^\s*//' | grep -vE '^\s*\*' || true)
ZINDEX_HITS=$(only_new "$ZINDEX_HITS")
if [ -n "$ZINDEX_HITS" ]; then
  echo "WARN: z-index values outside the token scale (10, 50, 60, 70):"
  echo "$ZINDEX_HITS"
else
  echo "  ✓ z-index values follow the token scale"
fi

# ── 13. Multiple h1 elements in a single file ────────────────
# Rule: accessibility.md — "One h1 per page."
echo "==> [accessibility] Checking for multiple h1 in a single file"
MULTI_H1=0
for f in $(grep -rlE '<h1\b' "$TARGET_DIR" $EXCLUDE $EXCLUDE_FILES --include='*.tsx' --include='*.jsx' 2>/dev/null); do
  if [ -n "$SINCE" ] && [ -z "$(only_new "$(grep -nE '<h1\b' "$f" | sed "s|^|$f:|")")" ]; then continue; fi
  H1_COUNT=$(grep -cE '<h1\b' "$f" || true)
  if [ "$H1_COUNT" -gt 1 ]; then
    echo "WARN: $f has $H1_COUNT h1 elements — should be one per page."
    MULTI_H1=1
  fi
done
if [ "$MULTI_H1" -eq 0 ]; then
  echo "  ✓ No multiple-h1 issues found"
fi

# ── Summary ──────────────────────────────────────────────────
echo ""
if [ "$FAIL" -ne 0 ]; then
  echo "✗  UI audit FAILED — fix the items above."
  exit 1
else
  echo "✓  UI audit passed."
  exit 0
fi
