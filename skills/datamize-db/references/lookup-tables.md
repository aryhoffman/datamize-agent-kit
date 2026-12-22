
# Lookup Tables

- Use normalized lookup/reference tables for controlled vocabularies that may gain attributes, sort orders, or localization/labels over time.
- Include a stable machine `code` (unique) and human-readable `label`, plus `sort_order` and `is_active` where UI selectors consume them.
- Reference lookup tables via foreign keys rather than scattering free-text strings across domain tables.
- `sort_order` is unique within the table (add a unique constraint). Two rows with the same `sort_order` show in a random order on screen.
- Change `sort_order` (or labels) with a migration, matched by `code` or name, never by editing seed data: seed data never runs on staging or production.

## Not decided: lookup table or `CHECK (x in (...))`

Open question for Aryeh (2026-12-22). Misameach uses `CHECK (x in (...))` in 69 places (role, status, client type, colour and more) and lookup tables for lists that admins manage (situation types, activity types). The options are lookup tables for everything, or `CHECK` for fixed values that the code branches on and lookup tables for lists admins edit.

Until it is decided: follow the pattern already used for that kind of value in the app, never use a Postgres `enum`, and tell the user which one you chose.
