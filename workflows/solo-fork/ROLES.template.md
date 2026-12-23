# {{PROJECT}} roles

As of {{TODAY}}. Workflow: **solo-fork** (workcraft) — one owner working on a fork of an
upstream project, or on a repo of their own. Each role works in its own checkout in this workspace, so one role's
half-done work never mixes with another's. A role is a job, not a person: the owner or an agent
session can take several roles, but only one writing agent per worktree at a time.

## Roles at a glance

| Role | Job | Works in | Branch | Hands off |
|---|---|---|---|---|
| Coordinator (the owner) | Assigns tasks, pins bases, decides findings, integrates | this workspace, `tasks/` | none | Task records |
| Developer | Builds on the fork's main line | `{{MAIN_CHECKOUT}}/` | `{{MAIN_BRANCH}}` | Commits for review |
| Isolated developer | Works on one issue apart from the main line | `{{PROJECT}}-<issue>/`, one per issue | `{{BRANCH_PREFIX}}<issue>` | The issue branch for review |
| Code reviewer | Reviews a range and reports findings; changes no code | `{{PROJECT}}-Review/` (or a fresh `{{PROJECT}}-Review-<topic>/`) | detached at the reviewed commit | A findings list |
| Fixer | Fixes the findings the owner approved | `{{PROJECT}}-Fix/` | `{{BRANCH_PREFIX}}review-fixes` | Fix commits, tests run |
| Tester | Checks a build against the feature contract | `{{PROJECT}}-Test/` | detached at the assigned commit | Pass/fail report with commands and results |
| Reference (only with an upstream) | Read-only clone of upstream, for comparison | `{{PROJECT}}-Upstream/` | upstream's default branch | — |

All worktrees except the reference are linked to `{{MAIN_CHECKOUT}}/`:
`git -C {{MAIN_CHECKOUT}} worktree add ../<folder> <branch>`.

## Coordinator

- The owner coordinates: checks live worktree and branch state, picks an explicit base, and
  records each assignment in `tasks/<task-id>.md` from `HANDOFF.template.md` (owner, role,
  worktree, scope, dependencies, full base commit).
- Only the coordinator assigns a worktree; two agents never claim the same checkout.
- A dependent task starts only when the commit it needs exists; a branch name alone does not
  pin a dependency.
- Integration (merging an issue branch into the main line) and cleanup are separate,
  deliberate steps — never a side effect of setup or review.

## Developer and isolated developer

- The developer works on the fork's main line `{{MAIN_BRANCH}}` in `{{MAIN_CHECKOUT}}/`, and
  keeps a fork in sync with its upstream (`git fetch upstream`, then rebase or merge as the
  project's guide says; rebasing a pushed line needs the owner's OK).
- An isolated issue gets its own worktree and branch, from the line it belongs to, touching
  only what the issue needs. When it is reviewed and integrated, its worktree is removed (ask).
- Both follow the repo's own rules (`AGENTS.md`, `CONTRIBUTING.md`, known pitfalls), and do not
  fix review findings on the side.

## Code reviewer

- Reviews a detached checkout at a full commit; never repoints a review checkout another review
  is using — creates a fresh one instead:
  `git -C {{MAIN_CHECKOUT}} worktree add --detach ../{{PROJECT}}-Review-<topic> <head-sha>`.
- Reviews the whole range from the merge base with the review target, not just the last task's
  base, so a stack of branches is covered.
- Reports each finding with file and function, what goes wrong, and a concrete failure case.
  Findings are claims until verified. Changes no code; the owner decides.

## Fixer

- Fixes only findings the owner approved, recording their IDs.
- Per finding: reproduce it with a test; check it fails on the old code; fix the root cause; run
  the affected suites. Reports false findings back. One commit per finding or root cause.

## Tester

- Tests the exact commit assigned, in a detached checkout; records the full commit, how the
  artifact was built, the commands, and the actual results. Compiling or reading code is not a
  device test.
- Shared devices or desktop sessions (installing a system component, restarting a service) go
  to one tester at a time; builds and unit tests in separate worktrees can run in parallel.
- Reports pass or fail with "How to reproduce" steps; does not fix what fails.

## Upstream

Skip this section when the project has no upstream.

- Nothing is sent upstream automatically. Contributing a change upstream is the owner's
  decision; when it happens, prepare it like a PR: a clean branch from upstream's default
  branch, the project's commit conventions, owner review before pushing.

## How work flows

```mermaid
flowchart LR
    Coord[Coordinator<br/>tasks/] -->|assigns| Dev[Developer<br/>main line]
    Coord -->|assigns| Iso[Isolated developer<br/>one branch per issue]
    Dev --> Rev[Code reviewer<br/>detached]
    Iso --> Rev
    Rev -->|findings| Owner{Owner decides}
    Owner -->|approved| Fix[Fixer]
    Owner -->|rejected| Done[No change]
    Fix --> Test[Tester<br/>pinned commit]
    Test -->|fail| Fix
    Test -->|pass| Integ[Owner integrates<br/>into the main line]
    Integ --> Clean[Remove the issue worktree]
```

## Skills per role

`"{{WORKCRAFT}}/core/scripts/role-skills.sh" <worktree> <role>` (mapping in
`role-skills.conf`, next to this file).
