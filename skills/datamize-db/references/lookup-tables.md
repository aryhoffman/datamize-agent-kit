
# Lookup Tables

- Use normalized lookup/reference tables for controlled vocabularies that may gain attributes, sort orders, or localization/labels over time.
- Include a stable machine `code` (unique) and human-readable `label`, plus `sort_order` and `is_active` where UI selectors consume them.
- Reference lookup tables via foreign keys rather than scattering free-text strings across domain tables.
- `sort_order` is unique within the table (add a unique constraint). Two rows with the same `sort_order` show in a random order on screen.
- Change `sort_order` (or labels) with a migration, matched by `code` or name, never by editing seed data: seed data never runs on staging or production.
