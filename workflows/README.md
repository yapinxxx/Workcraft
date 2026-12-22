# workflows

Each workflow is one way of running a kind of project. It holds only what differs between
workflows (roles, workspace docs, the worktree skill, role → skill mapping); everything shared
lives in [`../core/`](../core/README.md). A project picks one with `WORKFLOW=` in its
`project.env`.

| Workflow | Fits | Roles |
|---|---|---|
| [team-forge-pr](team-forge-pr/README.md) | Team product repo, changes land through reviewed PRs | Manager, developer, reviewer, fixer, tester, PR preparer |
| [solo-fork](solo-fork/README.md) | One person on a fork of an upstream project | Coordinator (owner), developer, isolated developer, reviewer, fixer, tester, reference |

## Files every workflow provides

| File | Becomes |
|---|---|
| `README.md` | — (describes the workflow: fits, roles, differences, origin) |
| `ROLES.template.md` | `ROLES.md` in the overlay |
| `WORKSPACE-README.template.md` | `README.md` in the overlay |
| `CLAUDE.template.md` | `CLAUDE.md` in the overlay (imports the agreement and profile) |
| `AGENTS.template.md` | `AGENTS.md` in the overlay, for Codex; its `## Rules` must match `CLAUDE.template.md` |
| `role-skills.conf` | `role-skills.conf` in the overlay |
| `skills/<name>/` | `<slug>-<name>` in the knowledge repo's `skills/` |

## Adding a workflow

Copy the closest one, change what differs, and write its `README.md` with the comparison and its
origin as a *kind* of project. A new workflow usually comes from a retro: the project that needed
it records why the existing ones did not fit.
