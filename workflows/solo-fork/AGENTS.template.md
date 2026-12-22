# {{PROJECT}} workspace

- Before acting, read `{{WORKSPACE}}/README.md`, `{{WORKSPACE}}/ROLES.md`, the shared
  agreement at `{{WORKCRAFT}}/core/agreement/AGREEMENT.md`, and the owner preferences at
  `{{WORKCRAFT}}/profile/PROFILE.md`. Use the assigned role and task
  or handoff. Confirm the worktree and its current Git state before editing.
- For product work, also read the checkout's own instructions. Keep workspace coordination
  and project knowledge in their respective locations outside the product repo.
- Before starting or resuming work, use `${{SLUG}}-knowledge-resume`. If the skill is absent,
  read `{{KNOWLEDGE}}/skills/{{SLUG}}-knowledge-resume/SKILL.md` directly. Record workflow
  findings with `${{SLUG}}-workflow-feedback`.
- Use the project's approval rules for pushes, integration and cleanup. Ask before
  assigning work to another agent unless the owner has already authorized delegation.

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
