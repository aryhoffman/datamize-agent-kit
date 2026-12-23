# Seed data and migrations

- Migrations own every row that must exist in every environment (lookup values, defaults). `seed.sql` holds local demo and test data only.
- `seed.sql` never inserts a row that a migration already inserts. When a migration starts inserting a row, remove that row from the seed in the same change. (Otherwise `supabase db reset` fails on the duplicate.)
- Never "fix" a duplicate with `on conflict ... do update set id = ...`: it can change ids that other rows point to. Remove the duplicate at its source instead.
- Seed data never runs on staging or production. Anything users must see there (rows, order, labels) belongs in a migration.
- After changing migrations or the seed, `supabase db reset` must run clean.

## Generated types

Apps that use typed database access (TypeScript, Swift, Go, ...) generate the types from the database, never write them by hand.

- The app has a `gen:types` script in `package.json` that writes the types file from the **local** database, for example:
  `"gen:types": "supabase gen types --lang typescript --local --schema public > src/lib/database.types.ts"`.
  Use the app's own path and language. On Supabase CLI v3 or later the local database is the default and `--local` can be dropped.
  If `--local` fails because the CLI and the local stack are different versions, point at the local database directly: `--db-url postgresql://postgres:postgres@127.0.0.1:54322/postgres` (the default local port; check `supabase status`).
- If the app formats its code (Prettier or similar), the script formats the types file too, so regenerating unchanged types makes no diff: `... > src/lib/database.types.ts && prettier --write src/lib/database.types.ts`.
- Run it with the same Supabase CLI that runs the local stack (the app's own, `node_modules/.bin/supabase`, if it has one; `npm run` uses it automatically).
- Run it after every migration and commit the result with the migration.
- `preflight.sh` and the CI template run `gen:types` and fail if the committed types were out of date.
- Never generate types from production (`--remote`/`--linked`) for the committed file: it must match the migrations in the repo.

