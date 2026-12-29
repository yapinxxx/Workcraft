# workflows

## Frameworks

A framework is the overall shape of a project; a workflow is one way of running it.

| Framework | Fits | Setting | Workflows |
|---|---|---|---|
| **Workcraft framework** (default) | A code project | none, or `FRAMEWORK=workcraft` | `team-forge-pr`, `solo-fork` |
| **Vault framework** (in trial) | A notes vault run by managers, with no code of its own | `FRAMEWORK=vault` | [`notes-vault`](../docs/proposals/notes-vault-workflow.md), still a proposal |

- **Where it is recorded:** `FRAMEWORK=` in `workcraft.env` in the project's knowledge repo. A project
  without the line uses the Workcraft framework.
- **How people and agents see it:** a project on another framework names it in the first lines of its
  knowledge repo's `README.md` and of the instructions its agents load (`CLAUDE.md`, `AGENTS.md`).
- **Folder names stay plain:** `<Project>-Knowledge`, without the framework's name.
- `new-project.sh` does not read `FRAMEWORK=`. It sets up the Workcraft framework only.

## Workflows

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
| `ROLES.template.md` | `ROLES.md` in Leeway |
| `WORKSPACE-README.template.md` | `README.md` in Leeway |
| `RULES.template.md` | One set of rules rendered into both client entries by the [shared adapters](../core/agents/ACTIONS.md) |
| `role-skills.conf` | `role-skills.conf` in Leeway |
| `skills/<name>/` | `<slug>-<name>` in the knowledge repo's `skills/` |

## Adding a workflow

Copy the closest one, change what differs, and write its `README.md` with the comparison and its
origin as a *kind* of project. A new workflow usually comes from a retro: the project that needed
it records why the existing ones did not fit.
