# Auth & RLS Checklist

- [ ] Server Actions and Route Handlers verify authenticated user and authorization before mutating state.
- [ ] Every user-scoped or multi-tenant table has `ENABLE ROW LEVEL SECURITY` and explicit policies.
- [ ] Service-role client (`SUPABASE_SERVICE_ROLE_KEY`) is restricted to trusted server contexts and never exposed to the browser.
- [ ] Request/form inputs are validated with schema checks before DB writes.
- [ ] Errors are logged safely on the server while returning clean responses to the client.