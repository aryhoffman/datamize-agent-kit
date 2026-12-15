---
name: datamize-app-architecture
description: Guides React and Next.js App Router architecture, Server vs. Client Component boundaries, data fetching, async loading/empty/error states, and structured observability across Datamize apps. Use when structuring routes, components, data flows, mutations, or error/loading boundaries.
---

# Datamize App Architecture

## Workflow
1. **Keep Server Components as the default** for data loading and initial rendering; push `'use client'` down to leaf interactive controls, forms, and stateful widgets.
2. **Separate concerns cleanly:** Keep domain/data helpers in `lib/` or server modules rather than embedding complex business logic inside JSX or client hooks.
3. **Design complete async & interaction states:** Every data-driven screen or mutation flow should handle loading, empty, error, and submitted/disabled states explicitly.
4. **Add structured diagnostics:** Log meaningful error context (route, action, entity/request ID where safe) without dumping secrets or PII.