#!/usr/bin/env bash
set -euo pipefail

echo "==> Typechecking"
npx tsc --noEmit

echo "==> Linting"
npm run lint

if npm run | grep -qE '^\s*test\b'; then
  echo "==> Running tests"
  npm test -- --run 2>/dev/null || npm test
fi

echo "==> Building"
npm run build

