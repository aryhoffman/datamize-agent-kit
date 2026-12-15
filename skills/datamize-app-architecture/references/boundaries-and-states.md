# Boundaries & UI States

- **Server vs. Client:** Avoid marking top-level pages `'use client'` unless client-only APIs are required; pass serializable props down.
- **Mutations:** Revalidate affected paths/tags or refresh state cleanly after mutations, and surface clear field and form errors.
- **States:** Never leave a fetch or mutation stuck silent—always render loading, empty, error, and success feedback.