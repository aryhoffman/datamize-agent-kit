---
name: datamize-app-architecture
description: Datamize rules for how app code is organised, whatever the framework (web or mobile). Use when adding or restructuring screens, data loading, saving, error handling or logging. Apply the rules without being asked.
---

# Datamize app architecture

These rules hold in any framework. Follow the framework's own conventions for how to do each one, and the app's `docs/DESIGN_DECISIONS.md` (or `AGENTS.md`) for which framework and libraries it uses. When the framework has an official skill or guide, use it too.

## Rules

1. **Data access lives in one place, not in screens.** Queries, RPC calls and data shaping go in a data layer (for example `lib/data/` or one module per area). Screens call that layer; they don't build queries inline.
2. **Privileged work runs on the server.** Anything that needs a secret, the service-role key or trust (sending messages, charging, admin actions) runs in server code or an edge function, never in browser code. See `datamize-security`.
3. **One user action is one call.** If an action changes more than one table, it is one RPC (`datamize-db`), not several calls from the screen. After it succeeds, refresh the data that changed.
4. **Every screen that loads data handles four states:** loading, empty, error and loaded. Every action handles working, success and failure, and can't be sent twice while it is working. How each looks is in `datamize-ui` (`states.md`, `feedback.md`).
5. **Errors are caught where the user can act on them.** A failed load shows an error state with a retry; a failed save keeps what the user typed and says what went wrong. Nothing fails silently.
6. **Logs help find the problem without exposing anyone.** Log the screen or endpoint, the action and the record id; never secrets, tokens or personal data.
7. **Types follow the database.** Use the TypeScript types generated from the database (or the language's equivalent) for every query and RPC, and regenerate them after every schema change with the app's `gen:types` script.
8. **Create and edit share one form and its validation.** When one screen creates an entity and another edits it, they use the same form component, or at least the same validation function, so a required field or save-gate can't be enforced in one and forgotten in the other. Duplicated forms drift, and a rule present on create but missing on edit is invisible on screen — the edit form looks fine while accepting input the create form rejects. See `datamize-ui` (`controls/forms.md`, "Create and edit forms match").

Detail: `references/boundaries-and-states.md`.
