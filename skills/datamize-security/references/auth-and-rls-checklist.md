# Security checklist

- [ ] Every table the app reaches has RLS and the policies in `datamize-db` `rls-patterns.md`.
- [ ] Every multi-table or trusted write goes through an RPC that checks the caller (`datamize-db` `functions-and-rpc.md`).
- [ ] Every server endpoint and edge function verifies the signed-in user with Supabase Auth, and checks they may touch this record.
- [ ] Every input (body, params, files, webhook payload, RPC arguments) is validated against a schema before use.
- [ ] The service-role key and other secrets appear only in server code, edge function secrets or CI secrets. Browser code and browser-exposed env variables hold only the anon key and public values.
- [ ] No `.env` file with real values is committed.
- [ ] Every webhook receiver verifies the sender's signature or shared secret.
- [ ] Errors shown to users are short and generic; details are logged on the server, without secrets or personal data.
