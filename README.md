# Datamize Agent Kit

Shared AI coding skills for Datamize apps built on Supabase, whatever the framework. Keeps UI,
database, security and architecture rules consistent across projects.

## What is in the kit

| Skill | Covers |
| --- | --- |
| `datamize-db` | Tables, soft delete, lookup tables, RLS, RPCs, status history, migrations, database tests. Shared foundation in `assets/foundation.sql` |
| `datamize-supabase` | Environments, migrations, advisors, the production guard |
| `datamize-security` | Sign-in and permission checks, input validation, secrets, webhooks, safe errors |
| `datamize-app-architecture` | Data layer, server vs browser, one action one call, screen states, logging |
| `datamize-ui` | Layout, controls, buttons, forms, tables, states, tokens, wording, accessibility. Stack mappings in `references/stacks/` |
| `datamize-testing` | Definition of done and `preflight.sh` |

Each skill has a `SKILL.md` (the rules, applied without being asked) and a `references/` folder with the detail. Hooks: a guard that blocks or asks before dangerous Supabase commands, and a reminder to run the preflight.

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

Also commit, if the app uses Supabase, `supabase/production-project-ref` (one line: the production project ref), and an `AGENTS.md` from `templates/AGENTS.md.template`.

### 2. Once per person, per machine

1. **GitHub access** (needed while the kit repository is private). Claude Code clones it with your machine's own git credentials, without prompting. Either have an SSH key for GitHub loaded in `ssh-agent`, or run `gh auth login` and then `gh auth setup-git`. Without an SSH key, also set `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1`.
2. Open the app in Claude Code (VS Code or terminal) and **trust the folder** when asked. The marketplace is registered only in a trusted folder.
3. Type `/plugins`, find **datamize-agent-kit** and **Install** it. Enabling it in the app's settings doesn't install it by itself.
4. In `/plugins` → **Marketplaces** → **datamize**, turn on **auto-update**, so pushed changes arrive on their own. Without it, run `/plugin marketplace update datamize`.
5. Start a new chat and ask "List the skills you have whose names contain datamize". You should see six, named `datamize-agent-kit:...`.

## Working on the kit itself

To see your kit edits immediately instead of the GitHub copy, point the `datamize` marketplace at your local folder in the app's `.claude/settings.local.json` (personal, never committed; add it to the app's `.gitignore`):

```json
{
  "extraKnownMarketplaces": {
    "datamize": {
      "source": { "source": "directory", "path": "/absolute/path/to/datamize-agent-kit" }
    }
  }
}
```

Local settings override the project's entry. Edits then load at the next chat or after `/reload-plugins`, with no version bump. Push to GitHub when a change is ready for everyone.

## Versions

`plugin.json` has no `version` on purpose: everyone who installed from GitHub follows the latest commit. To hold everyone on a release instead, add a `version` and bump it on every release.

## Git

Repository: `github.com/aryhoffman/datamize-agent-kit`. Commit email for kit work: `raman@datamizesolutions.com`.
