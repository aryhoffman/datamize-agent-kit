Changes to the datamize-ui skill.

## v1.0 — 2026-12-21

Initial release.

### Enforcement

- `scripts/audit-ui.sh`: static checks for hardcoded colours, arbitrary px values, raw form elements and missing labels.
- `scripts/a11y-audit.spec.ts`: Playwright and axe-core WCAG 2.2 AA scan at 1280px and 390px.
- `PreCommit` hook runs the UI audit before every commit.

### References

- Added `foundations.md`, `layout.md`, `feedback.md`, `overlays.md`, `accessibility.md`, `content.md` and `review.md` (all default status).
- Added `controls/date-time.md` for date and time pickers (default rules from Misameach patterns).
- Added `README.md` for onboarding: registration, invocation, scripts and file map.

### Forms

- Validate inline, and disable Save until the form is valid, with no tooltip on the disabled button.
- Validate on blur, with a stronger rule for when errors appear.
- Added a form audit checklist.
- The required-fields note takes `mt-5` spacing and is right-aligned.

### Tokens

- Added notes that dark mode is off unless the app has it.
- Added category colours and tap target sizes.

### Already decided before this branch

- `controls/select.md`, `controls/data-table.md` and `controls/forms.md`.
- `states.md`, `buttons.md` (now complete), `lists.md` and `tokens.md`.
