# Staging vs. Production & Advisors

- **Local / Branch / Staging:** Apply and test migrations, seed/fixture data, RLS policies, and edge/server flows against non-production first.
- **Production:** Promote only reviewed, tested migrations; verify backward compatibility for rolling deployments.
- **Advisor Triage:** Address all RLS, auth exposure, and unindexed foreign key warnings before closing database tasks.