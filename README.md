# Datamize Agent Kit

Shared AI coding skills for Datamize React, Next.js and Supabase apps. Keeps UI,
database, security and architecture rules consistent across projects.

## What is in the kit

| Skill                       | Covers                                                               |
| --------------------------- | -------------------------------------------------------------------- |
| `datamize-ui`               | Controls (select, data table, forms), buttons, states, tokens, lists |
| `datamize-db`               | Lookup tables, seed and migrations, naming                           |
| `datamize-supabase`         | RLS, functions, edge cases                                           |
| `datamize-app-architecture` | Folder layout, routing, state                                        |
| `datamize-security`         | Auth, secrets, headers                                               |
| `datamize-testing`          | What to test, how to name tests                                      |

Each skill has a `SKILL.md` and a `references/` folder with the detailed rules.

## Install in a project

Open Claude Code in the project (VS Code or terminal) and run:

```
/install-plugin /path/to/datamize-agent-kit
```

For example:

```
/install-plugin /path/to/datamize-agent-kit
```

After install, Claude Code sees the skills and loads the right reference file
before writing UI or DB code.

Repeat for each project that should follow these rules (e.g. misameach-app,
tru-optic_app).

## Update after changes

The plugin reads from the kit folder directly. Edit a reference file, and the
next Claude Code session picks up the change. No reinstall needed unless
`plugin.json` changes.

## Git

The kit will have its own repo once created. Until then it lives as a local
folder. Do not `git init` — wait for the repo.

Commit email for kit work: `raman@datamizesolutions.com`
