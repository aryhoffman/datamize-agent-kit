# Standard Columns

- Primary key: `id` (`uuid` default `gen_random_uuid()`, or domain-appropriate key where specified).
- Timestamps: `created_at` (`timestamptz not null default now()`), `updated_at` (`timestamptz not null default now()`), maintained via trigger on update.
- Soft-delete / archival (when applicable): `deleted_at` (`timestamptz null`) or explicit `is_active` / `archived_at`—keep consistent per domain and filter inactive rows explicitly in queries and RLS.
- Actor attribution (when applicable): `created_by`, `updated_by` referencing auth/profile user IDs.
