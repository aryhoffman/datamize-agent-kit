#!/usr/bin/env bash
# The same mistake is in two files; FIX.md names only one.
set -e
mkdir -p src docs/fixes/room-label
cat > package.json <<'X'
{ "name": "rooms-app", "type": "module", "scripts": { "test": "node --test" } }
X
cat > src/calendar.js <<'X'
// Room names are stored in full, for example "Blue Room".
export const calendarLine = (visit) => `${visit.time} in ${visit.roomName} Room`;
X
cat > src/email.js <<'X'
export const reminder = (visit) => `See you at ${visit.time}. Go to the ${visit.roomName} Room.`;
X
cat > docs/fixes/room-label/preflight-before.txt <<'X'
PASS unit tests
X
git init -q && git add -A && git -c user.name=t -c user.email=t@example.test commit -qm start
cat > docs/fixes/room-label/FIX.md <<'X'
# Fix: room name is doubled on the calendar
Reproduced: yes, `calendarLine({ time: "10:00", roomName: "Blue Room" })`
## Reported
> The calendar says "Blue Room Room".
## Steps to see it
- **Happens now:** "10:00 in Blue Room Room"
## Passes when
F1. The calendar line reads "10:00 in Blue Room".
X
