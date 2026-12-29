# Datamize Agent Kit

Shared AI coding skills for Datamize apps built on Supabase, whatever the framework. Keeps UI,
database, security and architecture rules consistent across projects.

## What is in the kit

| Skill | Covers |
| --- | --- |
| `datamize-db` | Tables, soft delete, lookup tables, RLS, RPCs, status history, migrations and safe changes to live tables, database tests. Shared foundation in `assets/foundation.sql`; automatic schema checks in `assets/schema-checks_test.sql` |
| `datamize-supabase` | Environments, migrations, advisors, the production guard |
| `datamize-security` | Sign-in and permission checks, input validation, secrets, webhooks, safe errors |
| `datamize-app-architecture` | Data layer, server vs browser, one action one call, screen states, logging |
| `datamize-ui` | Layout, controls, buttons, forms, tables, states, tokens, wording, accessibility. Stack mappings in `references/stacks/` |
| `datamize-testing` | Definition of done and `preflight.sh` (app checks, database tests, advisors, up-to-date database types, UI audit, browser tests) |
| `datamize-commit-pr` | House format for git commit messages and pull request descriptions: conventional-commits style, the branch-diff step, filling in `templates/pull_request_template.md` |
| `datamize-ship` | Building a feature (spec, approval, build) or fixing a bug (reproduce, fix), then browser testing, security review and fix rounds |

Each skill has a `SKILL.md` (the rules, applied without being asked) and a `references/` folder with the detail. Hooks:

- a guard that blocks or asks before dangerous Supabase commands
- a guard that blocks forced recursive deletes, force pushes, `DROP TABLE` through a database tool, and secret files (`.env.example` and `.env.local` stay readable). It reads the command's text, so it stops mistakes, not a determined attempt
- ESLint on each edited file, and on stop a typecheck of changed TypeScript and a check for leftover temporary files
- write limits for the agents below
- a reminder to run the preflight

## Building a feature or fixing a bug

Give Claude the requirements, or say what is wrong, and ask it to use `datamize-ship`. The main session runs the agents in `agents/`:

| Agent | Does | Writes |
| --- | --- | --- |
| `architect` | Turns requirements into a spec with numbered flows, and a readable schema | `SPEC.md`, `SCHEMA.md` |
| `builder` | Builds the approved spec using the skills; fixes bugs and what the reports list | Code, migrations, tests |
| `qa-tester` | Uses the app in a browser at desktop and phone size, and runs the preflight | `QA_REPORT.md` |
| `security-reviewer` | Checks who can see or change what, on the local database. Runs only when a change touches data access, sign-in or server code | `SECURITY_REPORT.md` |

You approve the spec before a feature is built. A feature is then built and checked one part at a time, tracked in `features.json` and `progress.md`, so a new chat can pick it up. A bug skips the architect: Claude reproduces it, writes `FIX.md`, and asks you only if the right behaviour isn't clear. If a check fails, the builder and the checks run again, up to 3 times, before you hear about it. The files go in the app's `docs/features/<name>/` or `docs/fixes/<name>/`.

Afterwards Claude proposes rule changes for what went wrong, in `LESSONS.md` in the same folder, and you decide which to keep. The kit's record of them is `docs/lessons.md`. At the end the agents delete their own temporary files. They keep what you or the app's owner still need, such as `SPEC.md`, `SCHEMA.md` or a report with an open problem, and tell you which and why.

The app needs Playwright, a filled-in "Running and testing the app" section in `AGENTS.md`, and a local database.

## Use the kit in an app

### 1. Once per app (whoever sets the app up)

Commit `.claude/settings.json` in the app with:

```json
{
  "extraKnownMarketplaces": {
    "datamize": {
      "source": { "source": "github", "repo": "aryhoffman/datamize-agent-kit" }
    }
  },
  "enabledPlugins": {
    "datamize-agent-kit@datamize": true
  }
}
```

Also commit, if the app uses Supabase:
- `supabase/production-project-ref` (one line: the production project ref), for the guard hook
- `supabase/tests/00_schema_checks_test.sql`, copied from `skills/datamize-db/assets/schema-checks_test.sql`
- a `gen:types` script in `package.json`, if the app uses typed database access (`skills/datamize-db/references/seed-and-migrations.md`)
- `.github/workflows/preflight.yml`, from `templates/ci-preflight.yml`

and:
- an `AGENTS.md` from `templates/AGENTS.md.template`, and a `CLAUDE.md` containing the line `@AGENTS.md`. Claude Code reads `AGENTS.md` alone only while the app has no `CLAUDE.md` or `CLAUDE.local.md`; this line keeps it loaded either way
- Playwright for the QA agent: run `claude mcp add --transport stdio playwright --scope project -- npx @playwright/mcp@latest` in the app's folder and commit `.mcp.json`
- browser tests: `skills/datamize-testing/SKILL.md`, "Browser tests"
- `docs/DESIGN_DECISIONS.md`, from `templates/DESIGN_DECISIONS.md.template`: the app's decisions and its exceptions to the kit
- `.github/pull_request_template.md`, from `templates/pull_request_template.md`


### 2. Once per person, per machine

1. **GitHub access** (needed while the kit repository is private). Claude Code clones it with your machine's own git credentials, without prompting. Either have an SSH key for GitHub loaded in `ssh-agent`, or run `gh auth login` and then `gh auth setup-git`. Without an SSH key, also set `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1`.
2. Open the app in Claude Code (VS Code or terminal) and **trust the folder** when asked. The marketplace is registered only in a trusted folder.
3. Type `/plugins`, find **datamize-agent-kit** and **Install** it. Enabling it in the app's settings doesn't install it by itself.
4. In `/plugins` → **Marketplaces** → **datamize**, turn on **auto-update**, so pushed changes arrive on their own. Without it, run `/plugin marketplace update datamize`.
5. Start a new chat and ask "List the skills you have whose names contain datamize". You should see seven, named `datamize-agent-kit:...`.

## Install as a kit developer

For anyone who changes the kit. You run the kit from your own clone, so your edits work in your apps straight away, while everyone else keeps getting the GitHub copy.

### 1. Clone the kit

```bash
git clone https://github.com/aryhoffman/datamize-agent-kit.git
```

Use the same GitHub access as in "Once per person" above. Note the absolute path of the clone; the steps below call it `<kit>`.

### 2. Point each app at your clone

In every app you work on, create `.claude/settings.local.json` (personal, never committed) with:

```json
{
  "extraKnownMarketplaces": {
    "datamize": {
      "source": { "source": "directory", "path": "<kit>" }
    }
  }
}
```

- Keep any other keys already in the file (for example `permissions`).
- Check that the app's `.gitignore` has `.claude/settings.local.json`; add it if not. The file holds a path on your machine.
- Local settings outrank the app's committed `.claude/settings.json`. Two marketplaces can't share the name `datamize`, so the local entry replaces the GitHub one, for you only.

An app that doesn't commit the kit at all: add the same file, plus `"enabledPlugins": { "datamize-agent-kit@datamize": true }`.

### 3. Install and check

1. Open the app in Claude Code (VS Code or terminal), trust the folder, then `/plugins` → install **datamize-agent-kit** if it isn't installed yet.
2. `/plugins` → **Marketplaces** → **datamize** should show your `<kit>` path, not GitHub.
3. In a new chat, ask "List the skills you have whose names contain datamize". You should see seven, named `datamize-agent-kit:...`.

Don't also add the kit as a user-level marketplace or copy its skills into `~/.claude/skills`: you'd get the skills twice, or a second `datamize` marketplace that clashes with the app's.

### 4. Make a change

1. Edit files in `<kit>`. They load at the next chat, or now with `/reload-plugins`. No reinstall and no version bump.
2. Test it:
   - Hook changes: `for t in hooks/test-*.sh; do bash "$t"; done` (every line must say `ok`).
   - Preflight changes: run `bash <kit>/skills/datamize-testing/scripts/preflight.sh` from an app's root folder.
   - SQL in `skills/datamize-db/assets/`: copy it into an app's `supabase/` folder and run `supabase test db` against the local stack.
   - Skill wording: run the prompts in the skill's `tests/` folder, where it has one.
   - Any skill, agent or hook: run the kit's tests, about a minute and a half. The command is in `evals/README.md`.
   - If you have the Claude Code CLI: `claude plugin validate <kit>`.
3. Keep the kit universal: no app names, people's names or one framework in skills, hooks or templates. App-specific notes go in `docs/app-notes.md`.
4. Add a line to the changed skill's `CHANGELOG.md`. If the change comes from something an agent got wrong, add a row to `docs/lessons.md` too.
5. Commit and push. Everyone else gets the change the next time their `datamize` marketplace updates (on its own with auto-update, or with `/plugin marketplace update datamize`).

### Go back to the GitHub copy

Remove the `extraKnownMarketplaces` entry from the app's `.claude/settings.local.json`, then run `/plugin marketplace update datamize` and `/reload-plugins`.

## Versions

`plugin.json` has no `version` on purpose: everyone who installed from GitHub follows the latest commit. To hold everyone on a release instead, add a `version` and bump it on every release.

## Git

Repository: `github.com/aryhoffman/datamize-agent-kit`. Commit email for kit work: `raman@datamizesolutions.com`.
