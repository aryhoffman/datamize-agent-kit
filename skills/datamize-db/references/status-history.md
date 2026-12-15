
# Status History Tracking

- When entity lifecycle transitions matter for auditability, reporting, or debugging, record state changes in a dedicated `<entity>_status_history` table rather than overwriting only a single `status` column.
- Capture `entity_id`, `from_status` (nullable on initial creation), `to_status`, `changed_at`, `changed_by`, and optional `reason` / `metadata` (`jsonb`).
- Keep status transitions and history writes atomic (same transaction or trigger/RPC) so current state and history cannot drift.
