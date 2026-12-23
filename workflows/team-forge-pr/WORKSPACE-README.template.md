# {{PROJECT}} workspace

Every checkout of {{PROJECT}} work on this machine, one folder per role. Roles and how work
moves between them: [ROLES.md](ROLES.md). Agent rules live in [AGENTS.md](AGENTS.md) and [CLAUDE.md](CLAUDE.md).
This folder is not a repo; nothing here is committed into the product.
`README.md`, `ROLES.md`, `AGENTS.md`, `CLAUDE.md`, `WORKFLOW-NOTES.md`, `HANDOFF.template.md` and
`role-skills.conf` are symlinks into the private overlay repo `{{OVERLAY}}`: edit them here,
commit them there. Personal worktree config lives in `{{OVERLAY}}/config/`.

Created {{TODAY}} from workcraft (`core/workspace`).

## Repositories

| Repo | Owns the `.git` | Linked worktrees |
|---|---|---|
| {{FORGE}}: `<owner>/<repo>` | `{{MAIN_CHECKOUT}}/` | everything under `{{PROJECT}}-*/` |

## Worktrees

| Folder | Branch | Role |
|---|---|---|
| `{{MAIN_CHECKOUT}}/` | `{{MAIN_BRANCH}}` | Reference copy. Pull only; never commit here |
| `{{PROJECT}}-Dev/<Feature>/` | `{{BRANCH_PREFIX}}Dev_<Feature>` | Developer, one per feature |
| `{{PROJECT}}-Review/` | detached | Code reviewer |
| `{{PROJECT}}-Fix/` | `{{BRANCH_PREFIX}}Fix_<Feature>`, detached when idle | Fixer |
| `{{PROJECT}}-Test/<Issue>-<Topic>/` | from `{{MAIN_BRANCH}}` | Tester, one per issue |
| `{{PROJECT}}-PR/<Feature>/` | `{{BRANCH_PREFIX}}PR_<Feature>` | PR preparer, one per PR; removed after merge. `{{PROJECT}}-PR/` stays |

`git -C {{MAIN_CHECKOUT}} worktree list` shows the live state.

## Naming

- Folders: Like-This. Branch names are never renamed once pushed.
- `.git/worktrees/<name>` = folder path with `/` → `-`.
- One key `<Issue>-<Topic>` per item ties together its external issue record, worktrees and branches.

## Common tasks

Run from `{{MAIN_CHECKOUT}}/` (the `{{SLUG}}-worktree` skill has the full steps):

- New feature: `git worktree add ../{{PROJECT}}-Dev/<Feature> -b {{BRANCH_PREFIX}}Dev_<Feature> origin/{{MAIN_BRANCH}}`
- New test: `git worktree add ../{{PROJECT}}-Test/<Issue>-<Topic> -b <branch> origin/{{MAIN_BRANCH}}`
- Review a branch: `git -C ../{{PROJECT}}-Review checkout --detach <tip>`
- Start fixes: `git -C ../{{PROJECT}}-Fix switch -c {{BRANCH_PREFIX}}Fix_<Feature> {{BRANCH_PREFIX}}Dev_<Feature>`
- New PR (after the owner's code review and OK): `git worktree add ../{{PROJECT}}-PR/<Feature> -b {{BRANCH_PREFIX}}PR_<Feature> origin/{{MAIN_BRANCH}}`
- Role skills: `~/github-project/workcraft/core/scripts/role-skills.sh <worktree> <role>`
- Personal config: `~/github-project/workcraft/core/scripts/link-config.sh {{OVERLAY}}/config <worktree>`
- Remove (ask first): `git worktree remove <path>` after checking for uncommitted work and that the branch is pushed or merged.

## Knowledge

The Project Manager keeps issue status in one external document folder.
[Project Knowledge]({{KNOWLEDGE}}/README.md) preserves confirmed decisions and lessons.
