# App notes

Notes about specific Datamize apps that the shared skills deliberately leave out. The skills in `skills/` are app-neutral; anything that names an app, a file in an app, or an app's own values goes here or in the app's own `docs/`.

## Tru-Optic

### Buttons catch-up

Its button default is 40px and its small size 36px, with a few hand-set 28px and 32px buttons, a solid-only `destructive`, a one-off `success` variant and 44 files with raw `<button>`. Move to `datamize-ui` `buttons.md` when Tru-Optic is next touched.

### Database

No `private` schema (helpers such as `is_admin()` live in `public`), no `supabase/tests/`, about 160 policies. Add `datamize-db` `assets/foundation.sql` and review it against the database skill before new database work.

## Misameach

- Buttons were converted to `buttons.md` on branch `ui/buttons-rule` (2026-12-16).
- Category chip colours use the starting values in `datamize-ui` `tokens.md` unchanged. No dark theme.
- Built on Base UI: see `select.md` §5a.
- Database review and bug list: `misameach-app/docs/db-review/`.
