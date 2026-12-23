# Seed data and migrations

- Migrations own every row that must exist in every environment (lookup values, defaults). `seed.sql` holds local demo and test data only.
- `seed.sql` never inserts a row that a migration already inserts. When a migration starts inserting a row, remove that row from the seed in the same change. (Otherwise `supabase db reset` fails on the duplicate.)
- Never "fix" a duplicate with `on conflict ... do update set id = ...`: it can change ids that other rows point to. Remove the duplicate at its source instead.
- Seed data never runs on staging or production. Anything users must see there (rows, order, labels) belongs in a migration.
- After changing migrations or the seed, `supabase db reset` must run clean.
