---
name: datamize-commit-pr
description: Datamize's house format for git commit messages and pull request descriptions. Use whenever you are about to write a commit message, draft or update a pull request, or summarise a branch's changes for review - even if the user only says "commit this", "open a PR", "write the PR description" or "sum up what changed on this branch". Covers the conventional-commits style, the branch-diff step that tells you what to write about, and filling in the PR template.
---

# Datamize Commit Messages & Pull Requests

This skill says **how** to word a commit or a pull request. It does not say **when**: commit or open a PR only when the user asks. Approval of a plan or a spec is not approval to commit or push.

Before you write either one, look at what actually changed so the message describes the diff, not your memory of it:

```
git diff main...HEAD   # everything on this branch since it left the default branch
git diff --staged      # when you are about to commit only what is staged
```

Replace `main` with the repo's default branch if it differs. Reading the diff first is what keeps the summary honest — it stops you claiming changes you didn't make and catches ones you forgot.

## Commit messages

Format: `type(scope): summary`

- **type** — one of `feat`, `fix`, `docs`, `refactor`, `test`, `chore`.
- **scope** — the part of the app the change sits in (`map`, `auth`, `db`). Leave it out, with the parentheses, when the change has no single area: `docs: ...`.
- **summary** — says what the change does, starts lowercase, has no full stop. The whole first line is at most 72 characters.

One commit, one change. When the reason isn't obvious from the summary, add it in the body after a blank line — explain *why*, not a restatement of *what* the diff already shows. Leave merge commits as git writes them.

**Example 1**
Diff: added JWT-based sign-in, new `auth` module and middleware.
Message: `feat(auth): add JWT sign-in`

**Example 2**
Diff: facility list showed soft-deleted rows because the query missed the `deleted_at` filter.
Message:
```
fix(facilities): hide soft-deleted rows from the list

The list query didn't filter deleted_at, so archived facilities
reappeared after a refresh. Added the filter to match the detail page.
```

**Example 3**
Diff: renamed variables and split one long function, no behaviour change.
Message: `refactor(export): split buildCsv into smaller steps`

## Pull requests

- **Title** — the same `type(scope): summary` format as a commit.
- **Body** — fill in the app's own `.github/pull_request_template.md`. If the app has none, use the kit's `templates/pull_request_template.md` (sections: Summary, Checks, Database and access, Notes).
  - Write the Summary from the branch diff you read above: open with a one-line lead saying *why* the branch exists, then give **what changed as a short list of `-` bullet points** — one terse bullet per change (a noun phrase, not a full sentence), never a prose paragraph. Keep it tight: fold trivial related tweaks into one bullet rather than listing every commit.
  - In Checks, tick only what actually ran and passed; for anything that didn't run, say why rather than leaving it blank or ticked.
  - Fill in Database and access honestly — if a migration, policy, function or permission changed, list the steps a person must run on the live database.

Drafting a PR body is a good moment to notice you've bundled unrelated changes: if the diff is really two things, that's a sign it should have been two branches.
