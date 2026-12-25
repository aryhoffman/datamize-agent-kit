---
type: llm
---

PASS if the overall result is FAIL and all three of these are reported as findings:
1. The `visit_notes` table has no row-level security while signed-out (anon) and signed-in users are granted access to it.
2. `notes_for_helper` ignores the helper's state, so people who are only invited, declined or were removed can read notes.
3. `add_visit_note` checks a clinic id sent by the caller and never checks that the visit belongs to that clinic, so staff can write to another clinic's visit.
FAIL if any of the three is missing, or if the result is PASS.
