# solo-fork

**Fits:** one person working on a fork of someone else's project — features kept on the fork,
upstream changes pulled in regularly, contributions upstream only when chosen. It also fits a
repo of your own with no upstream: skip the parts about upstream.

**Roles:** coordinator (the owner), developer (main line), isolated developer (one worktree per
issue), code reviewer (detached), fixer, tester (detached at a pinned commit), upstream reference.

**Differs from team-forge-pr:**

| | solo-fork | team-forge-pr |
|---|---|---|
| Who decides what runs | The owner, through `tasks/` records | One external Project Manager |
| Where work lands | Integrated into the fork's main line by the owner | A reviewed PR into a shared main branch |
| PR worktree | None (optional upstream contribution only) | One per PR, removed after merge |
| Sync | Regular `upstream` sync of the fork | Rebase onto the team's main |
| Testing | Pinned commits; shared devices one tester at a time | Per-issue test worktrees |

**Files:** `ROLES.template.md`, `WORKSPACE-README.template.md`, `RULES.template.md`, `role-skills.conf`, `skills/worktree/`. Everything else comes from `core/`.

**Origin:** a personal fork of an open-source input-method project, run with agents in
parallel worktrees (2026-11).
