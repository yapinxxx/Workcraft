# {{PROJECT}} workspace

Every checkout of {{PROJECT}} on this machine, one folder per role. Roles and how work moves
between them: [ROLES.md](ROLES.md). Agent rules live in [AGENTS.md](AGENTS.md) and [CLAUDE.md](CLAUDE.md).
This folder is not a repo; nothing here is committed into the fork.
`README.md`, `ROLES.md`, `AGENTS.md`, `CLAUDE.md`, `WORKFLOW-NOTES.md`, `HANDOFF.template.md` and
`role-skills.conf` are symlinks into the private overlay repo `{{OVERLAY}}`: edit them here,
commit them there.

Created {{TODAY}} from workcraft, workflow `solo-fork`.

## Repositories

| Repo | Folder | Remotes |
|---|---|---|
| My repo on {{FORGE}} | `{{MAIN_CHECKOUT}}/` (owns the linked worktrees) | `origin` = my repo, `upstream` = the original project (if there is one) |
| Upstream reference (only with an upstream) | `{{PROJECT}}-Upstream/` | separate clone, read-only |

## Worktrees

| Folder | Branch | Role |
|---|---|---|
| `{{MAIN_CHECKOUT}}/` | `{{MAIN_BRANCH}}` | Developer: the fork's main line |
| `{{PROJECT}}-<issue>/` | `{{BRANCH_PREFIX}}<issue>` | Isolated developer, one per issue |
| `{{PROJECT}}-Review/` | detached | Code reviewer (fresh `-Review-<topic>/` when busy) |
| `{{PROJECT}}-Fix/` | `{{BRANCH_PREFIX}}review-fixes` | Fixer |
| `{{PROJECT}}-Test/` | detached at the assigned commit | Tester |

`git -C {{MAIN_CHECKOUT}} worktree list` shows the live state; the table is a snapshot.

## Tasks

Each assignment is a record `tasks/<task-id>.md` copied from `HANDOFF.template.md`. Review and
test records name full commit SHAs; a later edit means the affected checks are redone.

## Common tasks

Run from `{{MAIN_CHECKOUT}}/` (the `{{SLUG}}-worktree` skill has the full steps):

- Sync with upstream, if there is one: `git fetch upstream`, then follow the fork's sync guide (ask before
  rewriting a pushed line).
- New issue: `git worktree add ../{{PROJECT}}-<issue> -b {{BRANCH_PREFIX}}<issue> {{MAIN_BRANCH}}`
- Review: `git worktree add --detach ../{{PROJECT}}-Review-<topic> <head-sha>`
- Test: `git -C ../{{PROJECT}}-Test checkout --detach <sha>`
- Role skills: `"{{WORKCRAFT}}/core/scripts/role-skills.sh" <worktree> <role>`
- Personal config: `"{{WORKCRAFT}}/core/scripts/link-config.sh" "{{OVERLAY}}/config" <worktree>`

## Knowledge

Confirmed knowledge, decisions and the backlog: [{{KNOWLEDGE}}]({{KNOWLEDGE}}/README.md) (start at
`WORK.md`). Work in progress: `{{VAULT}}/1. Projects/<Feature>/`.
