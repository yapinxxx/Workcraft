# team-forge-pr

**Fits:** a team product repo where every change reaches the shared main branch through a
reviewed PR on a forge (GitHub, Gitea…), possibly with release branches.

**Roles:** Manager (one per project, outside the repo), developer, code reviewer (detached),
fixer, tester, PR preparer (one PR worktree per PR).

**Key gates:**
- The owner decides which review findings get fixed.
- **Owner code review** in the dev worktree before any PR branch is built.
- A conflict with the base goes back through owner review before any push.
- A merged PR's worktree and branch are removed (ask first).

**Differs from solo-fork:** one external Project Manager instead of the owner coordinating directly;
work lands through PRs, not by the owner integrating; personal setup commits are dropped by the
PR preparer. See [`../solo-fork/README.md`](../solo-fork/README.md) for the comparison table.

**Files:** `ROLES.template.md`, `WORKSPACE-README.template.md`, `CLAUDE.template.md`,
`AGENTS.template.md`, `role-skills.conf`, `skills/worktree/`. Everything else comes from `core/`.

**Origin:** a team product project with reviewed PRs and release branches.
