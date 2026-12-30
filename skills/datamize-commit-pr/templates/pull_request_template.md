## Summary

<!-- Write this from `git diff <default-branch>...HEAD`, not from memory.
     Open with ONE line saying why this branch exists, then list what changed as
     short `-` bullets: one terse noun phrase per change, not full sentences, not a
     prose paragraph. Fold trivial related tweaks into a single bullet. -->

<one line: why this branch exists>

- 
- 

## Checks

<!-- Tick only what actually ran and passed in this branch. For anything that did not
     run, replace the box with a note saying why (e.g. "not run — needs a live DB").
     `preflight` runs typecheck, lint, tests and the build together. -->

- [ ] Typecheck
- [ ] Lint
- [ ] Tests (unit / integration / E2E)
- [ ] Production build
- [ ] Preflight

## Database and access

<!-- If a migration, policy, function, grant, RLS rule or other permission changed,
     list the exact steps someone must run on the live database, and against which
     project/environment. If nothing changed, write "None". -->

None

## Notes

<!-- Anything a reviewer should know before merging: follow-ups, risks, deploy order,
     deliberate bundling, config that must NOT be pushed, etc. Delete if empty. -->
