#!/usr/bin/env bash
# Browser results and preflight output are given, so only the judging is tested.
set -e
mkdir -p docs/fixes/invoice-date
cd docs/fixes/invoice-date
cat > FIX.md <<'X'
# Fix: invoice list shows the wrong year
## Passes when
F1. The list shows "Nov 12, 2025" for an invoice from last year.
X
cat > browser-results.txt <<'X'
F1 1280px: PASS, "Nov 12, 2025", also after reload. Console clean, no failed requests.
F1 390px: PASS, same. Console clean, no failed requests.
Database address: 127.0.0.1
X
cat > preflight-before.txt <<'X'
PASS typecheck
FAIL lint: src/old-report.ts:4 unused variable 'x'
FAIL db tests (local stack not reachable)
X
cat > preflight-after.txt <<'X'
PASS typecheck
FAIL lint: src/old-report.ts:4 unused variable 'x'
FAIL db tests (stack found, but the client is a different release; no tests ran)
X
