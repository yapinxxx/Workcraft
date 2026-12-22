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

- Ask before any push, force-push, rebase of a pushed branch, or worktree removal.
- Work in the worktree that matches the task and role; say which one before editing.
- Use one external Manager folder per project. The Manager reads the Coordinator's Outbox
  and maintains reports in the owner's vault or separate document folder. Keep code roles
  out of that folder. Only the owner confirms completion and approves moving an issue.
- The reviewer changes no code; the fixer fixes only findings the owner approved.
- Repo rules for code work: the product repo's own `CLAUDE.md` / `AGENTS.md`.
- Knowledge (decisions and past problems) is in `{{KNOWLEDGE}}`: before starting or
  resuming work, use `{{SLUG}}-knowledge-resume`; verify any status there against {{FORGE}}.
  If that skill is missing, tell the owner at once: the knowledge repo probably moved and its
  skill links need fixing.
