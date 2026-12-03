# {{PROJECT}} roles

As of {{TODAY}}. Work is split across six roles. The five code roles each work in their own
checkout in this workspace, so one role's half-done work never mixes with another's. The
Manager touches no code. A role is a job, not a person: the same person or agent session can
take several roles, but only one per worktree at a time.

## Roles at a glance

| Role | Job | Works in | Branch | Hands off |
|---|---|---|---|---|
| Manager | Runs one feature's tasks: order, next role, done criteria, handoff checks | `{{PROJECT}}-Manager/<Feature>/` (plain folder) + vault `1. Projects/<Feature>/` | none | Task order and status in the vault; closeout |
| Developer | Builds one feature, apart from other features | `{{PROJECT}}-Dev/<Feature>/` | `{{BRANCH_PREFIX}}Dev_<Feature>` | Commits for review |
| Code reviewer | Reviews a branch and reports findings; changes no code | `{{PROJECT}}-Review/` | detached at the reviewed commit | A findings list |
| Fixer | Fixes the findings the owner approved | `{{PROJECT}}-Fix/` | `{{BRANCH_PREFIX}}Fix_<Feature>`, detached when idle | Fix commits, tests run |
| Tester | Checks a branch or a deployed build against the issue | `{{PROJECT}}-Test/<Issue>-<Topic>/` | a test branch from `{{MAIN_BRANCH}}` | Pass/fail report |
| PR preparer | Tidies a reviewed dev branch onto `{{MAIN_BRANCH}}` for a PR | `{{PROJECT}}-PR/<Feature>/`, one per PR | `{{BRANCH_PREFIX}}PR_<Feature>` | A PR-ready branch and draft PR text |

Reference copy of `{{MAIN_BRANCH}}` (pull only, never commit): `{{MAIN_CHECKOUT}}/`.

## Manager

One per feature or problem, never one for the whole project.

- **Folder:** `{{PROJECT}}-Manager/<Feature>/`, a plain folder (not a worktree), holding only
  the role setup: `CLAUDE.md` (which feature, which vault folder), skill links.
- **Documents live in the vault** `{{VAULT}}/1. Projects/<Feature>/`, so archiving is one
  folder move. Its main note `<Feature>.md` is the item's single status record: background
  and links, ordered todos, decisions, a dated progress line per day.
- **Job:** decides task order and the next role; gives each role its context and what "done"
  means; checks each handoff before accepting it (findings verified, tests really run with
  output, automation-only results marked); reports in the vault. The owner decides.
- **Closeout,** when the owner says done: copies evidence worth keeping from worktrees into the
  vault folder; hands confirmed knowledge to the knowledge repo (`{{SLUG}}-knowledge-closeout`);
  the owner archives the vault folder.
- Changes no code, opens no worktree, posts nothing to {{FORGE}} without approval.

## Developer

- One worktree and branch per feature, so each can be built, tested and reviewed alone.
- Follows the product repo's own rules (`CLAUDE.md`, `AGENTS.md`, contributing guide).
- No commit before review, no push without asking.
- Does not fix review findings on the side; findings go to the fixer.

## Code reviewer

- Reviews in a detached worktree, so the review can never move a working branch:
  `git -C {{PROJECT}}-Review checkout --detach <tip>`.
- Reviews the whole range from the merge base: `git diff $(git merge-base origin/{{MAIN_BRANCH}} <tip>)..<tip>`.
- Reports each finding with file and function, what goes wrong, and a concrete failure case.
  Findings are claims until verified.
- Changes no code. The owner decides which findings to act on.

## Fixer

- Fixes only findings the owner approved, on a fix branch from the reviewed branch
  (a branch can be checked out in one worktree only):
  `git -C {{PROJECT}}-Fix switch -c {{BRANCH_PREFIX}}Fix_<Feature> {{BRANCH_PREFIX}}Dev_<Feature>`.
- Per finding: reproduce it with a test; check the test fails on the old code; fix the root
  cause; run the affected suites.
- Reports back when a finding turns out to be false. One commit per finding or root cause.
- Goes idle afterwards: `git switch --detach origin/{{MAIN_BRANCH}}`.

## Tester

- Checks against the issue, not only unit tests; reports pass or fail with the output and
  "How to reproduce" steps. Does not fix what fails.
- One worktree per issue: `{{PROJECT}}-Test/<Issue>-<Topic>/`, from `{{MAIN_BRANCH}}`.
- Logins in a browser are done by a human; never ask anyone to paste a password.

## PR preparer

- Starts only after the owner's code review is OK and the owner agreed to create the PR branch.
- Drops personal setup commits and rebases the feature onto `{{MAIN_BRANCH}}` in its own
  worktree `{{PROJECT}}-PR/<Feature>/`. `{{PROJECT}}-PR/` stays as a plain folder; several PRs
  can be open at once.
- Drafts the PR text; pushes or opens the PR only when the owner asks.
- **Conflict with the base** (at rebase, at a cherry-pick to a release branch, or later on
  {{FORGE}}): back through the owner — fix → owner reviews the resolution → PR. Reports where it
  conflicts and which merged change caused it; a design conflict is the owner's decision.
- After the PR is merged, removes only that PR's worktree and branch (ask first).

## How work flows

```mermaid
flowchart LR
    Mgr[Manager] -->|assigns| Dev[Developer]
    Dev --> Rev[Code reviewer]
    Rev -->|findings| Owner{Owner decides}
    Owner -->|approved| Fix[Fixer]
    Owner -->|rejected| Done[No change]
    Fix --> Test[Tester]
    Test -->|fail| Fix
    Test -->|pass| Merge[Merge fixes into dev branch]
    Merge --> OwnerRev{Owner code review<br/>in the dev worktree}
    OwnerRev -->|problem| Fix
    OwnerRev -->|OK| PR[PR preparer]
    PR -->|conflict| OwnerRev
    PR -->|merged| Clean[Remove that PR's worktree]
    Clean --> Mgr
```

**Owner code review** is required before any PR work. The owner reviews in
`{{PROJECT}}-Dev/<Feature>/` because it keeps the debug setup; a PR worktree drops it. The agent
says which worktree to open and gives `git diff origin/{{MAIN_BRANCH}}..HEAD`.

## Skills per role

Each worktree links only its role's skills, so a session loads what that job needs:
`~/github-project/workcraft/core/scripts/role-skills.sh <worktree> <role>`
(mapping in `role-skills.conf`, copied next to this file). Links are ignored by name in the
repo's `info/exclude`, so they never reach the product repo.
