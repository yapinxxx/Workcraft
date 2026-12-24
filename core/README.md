# core

Shared parts: used by every workflow, in any project. Nothing here names a company, product,
host or person. What differs between workflows (roles, workspace docs, the worktree skill) is in
[`../workflows/`](../workflows/README.md).

| Path | What | Used how |
|---|---|---|
| [`agreement/AGREEMENT.md`](agreement/AGREEMENT.md) | Working rules for agents: when to ask, review gates, reporting, git | Referenced by workspace `CLAUDE.md` and `AGENTS.md` |
| [`workspace/`](workspace/) | `WORKFLOW-NOTES.template.md` (findings about the workflow, tagged general or custom), `HANDOFF.template.md` (one task assignment) | Copied into the overlay |
| [`knowledge/`](knowledge/) | Knowledge repo skeleton: `README`, `GOVERNANCE`, `WORK`, `CLEANUP`, `templates/` | Copied into a new knowledge repo |
| [`skills/`](skills/) | `knowledge-resume`, `knowledge-capture`, `knowledge-closeout`, `workflow-feedback` (each workflow adds its own `worktree`) | Filled in and copied into the knowledge repo's `skills/` |
| [`scripts/`](scripts/) | `new-project.sh`, `role-skills.sh`, `link-config.sh` | Run from here |

See [role placement and client adapters](agents/README.md) for team and Vault setup.

## Changing a Manager home

After successful Manager activation, both clients share a private local record
under `~/.local/state/workcraft/managers/`, keyed by workflow, workspace or
vault root, and project slug. A different home stops activation before the
destination is created. Review both paths with the owner. For an approved
change, set `WORKCRAFT_CONFIRM_MANAGER_FROM` to the exact previous path for
one activation. Never persist that override. The owner decides separately
how to handle existing notes and old entries. The record is a warning aid.
A new device or changed project identity needs a fresh location check.

## Placeholders

Set in `project.env` (see [`../projects/example/project.env`](../projects/example/project.env)).

| Placeholder | Meaning | Example |
|---|---|---|
| `{{PROJECT}}` | Display name | `Acme` |
| `{{WORKFLOW}}` | Folder in `workflows/` | `team-forge-pr` |
| `{{SLUG}}` | Lowercase name, used in skill names | `acme` |
| `{{WORKSPACE}}` | Absolute path of the workspace folder (holds the role folders) | `/home/me/src/Acme-Project` |
| `{{OVERLAY}}` | Absolute path of the project's private overlay repo (workspace files, notes, config) | `/home/me/src/Acme-Overlay` |
| `{{MAIN_CHECKOUT}}` | Folder in the workspace that owns `.git` (reference copy of the main branch) | `Acme` |
| `{{KNOWLEDGE}}` | Absolute path of the knowledge repo | `/home/me/src/Acme-Knowledge` |
| `{{MAIN_BRANCH}}` | Integration branch | `main` |
| `{{BRANCH_PREFIX}}` | Prefix of personal branches | `me_` → `me_Dev_<Feature>` |
| `{{FORGE}}` | Where issues and PRs live | `GitHub` |
| `{{ISSUE_REF}}` | How an issue is written | `acme/app#42` |
| `{{VAULT}}` | Absolute path of the notes vault | `/home/me/Notes` |
| `{{SKILLS_DIR}}` | Where agent skills are linked from, for this project | `/home/me/.claude/skills/acme` |
| `{{COMMIT_LANG}}` | Language of knowledge-repo commits | `en-US` |
| `{{TODAY}}` | Set by the script | `2026-01-31` |
| `{{WORKCRAFT}}` | Set by the script: path of this repo | `/home/me/github-project/workcraft` |
| `{{WORKCRAFT_VERSION}}` | Set by the script: `git describe --tags` of this repo | `v0.1.0` |

## Naming conventions

- Folders: Like-This (each word capitalised, acronyms kept).
- Role folders in the workspace: `<Project>-Dev/<Feature>/`, `<Project>-Review/`,
  `<Project>-Fix/`, `<Project>-Test/<Issue>-<Topic>/`, `<Project>-PR/<Feature>/`.
- In team-forge-pr, the Manager uses one external document folder per project.
- An item key `<Issue>-<Topic>` (e.g. `42-Nightly-Report`) ties together the vault folder,
  worktrees and branches of one piece of work, so closing it is a search.

## Before resuming a copied project

Run `bash core/scripts/new-project.sh /path/to/project.env --check-paths` with
the destination settings. This read-only check looks for the rendered worktree description
and labeled inline path references in generated skills. A custom change to a
label or command can also trigger review. Review the named fields and preserve local
changes. Update the affected references and rerun. Normal bootstrap stops before
writing when existing skills need review. This check cannot validate arbitrary
custom paths or prove that a running client follows its instructions.
