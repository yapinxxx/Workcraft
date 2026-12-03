# {{PROJECT}} workspace

This folder holds every {{PROJECT}} checkout, one folder per role. All are git worktrees of
one repo; `{{MAIN_CHECKOUT}}/` owns the `.git`.

- Layout, naming and common commands: @README.md
- Roles and how work moves between them: @ROLES.md
- Working agreement (shared by all projects): @~/github-project/workcraft/core/agreement/AGREEMENT.md
- Owner's preferences: @~/github-project/workcraft/profile/PROFILE.md

## Rules

- Ask before any push, force-push, rebase of a pushed branch, or worktree removal.
- Work in the worktree that matches the task and role; say which one before editing.
- A Manager (`{{PROJECT}}-Manager/<Feature>/`) changes no code; it keeps the feature's documents
  in the vault `{{VAULT}}/1. Projects/<Feature>/`, never in a repo.
- The reviewer changes no code; the fixer fixes only findings the owner approved.
- Repo rules for code work: the product repo's own `CLAUDE.md` / `AGENTS.md`.
- Knowledge (decisions, past problems, backlog) is in `{{KNOWLEDGE}}`: before starting or
  resuming work, use `{{SLUG}}-knowledge-resume`; verify any status there against {{FORGE}}.
  If that skill is missing, tell the owner at once: the knowledge repo probably moved and its
  skill links need fixing.
