# {{PROJECT}} workspace (solo-fork)

This folder holds every {{PROJECT}} checkout, one folder per role. All except the upstream
reference are git worktrees of `{{MAIN_CHECKOUT}}/`.

- Layout and common commands: @README.md
- Roles and how work moves between them: @ROLES.md
- Working agreement (shared by all projects): @~/github-project/workcraft/core/agreement/AGREEMENT.md
- Owner's preferences: @~/github-project/workcraft/profile/PROFILE.md

## Rules

- Branch names and commits in `ROLES.md` / `README.md` are snapshots: check
  `git -C {{MAIN_CHECKOUT}} worktree list` and the checkout's `git status --short --branch` first.
- One writing agent per worktree, assigned in `tasks/`; work in the worktree that matches the
  task and role, and say which one before editing.
- Read the checkout's own `AGENTS.md`, `CONTRIBUTING.md`, known-pitfalls guide and
  `.claude/rules/` before changing it; private guidance in `CLAUDE.local.md` stays out of
  tracked files.
- Ask before any push, rebase of a pushed line, integration, or worktree removal. Nothing goes
  upstream without the owner's decision.
- The reviewer changes no code; the fixer fixes only findings the owner approved; the tester
  pins a full commit.
- Agents that do not load parent-folder instructions (some tools stop at the repo boundary):
  read the workspace entry for the active client (`AGENTS.md` or `CLAUDE.md`),
  `ROLES.md` and the assigned `tasks/<id>.md` before editing.
- Knowledge is in `{{KNOWLEDGE}}`: before starting or resuming work, use
  `{{SLUG}}-knowledge-resume`. Workflow findings: `{{SLUG}}-workflow-feedback`.
