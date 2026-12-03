---
status: current
authority: rules for this knowledge repo — who decides, what goes where, when it is checked, what needs approval
source: workcraft core/knowledge, adopted {{TODAY}}
verified: {{TODAY}}
superseded_by:
expires:
---

# Governance of the {{PROJECT}} knowledge repo

Goal: when anyone returns to {{PROJECT}} work weeks or months later, they recover the context
quickly, understand earlier decisions, and continue without repeating investigations.

## Roles

| Role | Job |
|---|---|
| **Owner** | Decides rules and priorities, reviews the week's knowledge commits, approves what the table below marks "ask" |
| **Contributor** | Any developer or agent session: reads before working, records while working, closes out after merging, following the skills |

Records name roles (owner, reviewer, tester), never a person, so they still read correctly after
someone else takes over.

## One authority per kind of knowledge

| Kind | Authority | Where |
|---|---|---|
| What the code does | Code, tests, API spec | Product repo |
| How users use it | User guide | Product repo |
| How a module works, its commands and traps | Module `README.md` / `CLAUDE.md` | Product repo |
| Status of issues and PRs | {{FORGE}} (store the number only) | — |
| Why: decisions and rejected options | `decisions/<YYYY-MM-DD>-<slug>.md` | Here |
| A feature as it is now | `areas/<feature>.md` | Here |
| Work in progress: goal, state, next step, problems, pitfalls, drafts | `1. Projects/<Feature>/<Feature>.md` and its folder; paused: `1. Projects/_Paused/<Feature>/`; ongoing duties: `2. Areas of responsibility/<Area>/` | Vault `{{VAULT}}` |
| Backlog of untracked follow-ups | [WORK.md](WORK.md) Backlog | Here |
| Agent memory and skills outside this repo | Derived copies; each names its source | Agent config |

Everything else links to the authority instead of copying it. When a record and the code
disagree, the code wins and the record is corrected.

## Rhythm

| When | What | Skill |
|---|---|---|
| Before new work branched from `{{MAIN_BRANCH}}` | Read the related records, check their status in {{FORGE}}, give a short brief | `{{SLUG}}-knowledge-resume` |
| During development or fixing | Record decisions, problems, pitfalls and handoffs when they happen | `{{SLUG}}-knowledge-capture` |
| After a PR merges | Close out the item: area note, backlog, archive | `{{SLUG}}-knowledge-closeout` (Mode A) |
| Last workday of the week | Survey, propose the week's plan (including one efficiency experiment), do what the owner picks | `{{SLUG}}-knowledge-closeout` (Mode B) |
| First workday of the week | The owner reviews `git log reviewed..HEAD`, then `git tag -f reviewed <commit>`. Sessions remind the owner | — |

Every week is different, so the weekly plan is agreed each time, not run in full by default.

## What needs approval

| Free (no need to ask) | Ask the owner first | Never |
|---|---|---|
| Add or correct records here, and commit them | Delete a file here (archiving is free) | Write secrets |
| Push `main` to this repo's own remote; create and test `try/` branches | Run a recovery test or evals (they spend quota) | Copy this repo's content into a product repo |
| Fix stale status lines from {{FORGE}} | The weekly plan | Create issues or comments without approval |
| Draft issue and PR texts; log `EFF` lines | Edit agent memory or skills outside this repo | Push or rewrite a product repo outside its own workflow |
| | Merge a `try/` branch into `main` | Force-push, amend or rebase anything already pushed |
| | Delete worktrees, branches, containers, tags | Stage other people's files (`git add -A`, `git add .`) |

## Git workflow

`main` is the trunk; the owner's weekly review of `reviewed..main` replaces PR review. Switch to
PRs when a second person starts writing here.

```
git pull --rebase --autostash      # before starting
git add <own files only>
git commit -m "docs(scope): ..."
git pull --rebase --autostash && git push   # right after each commit, if a remote exists
```

- Push rejected: pull with rebase and push once more; still failing: stop and tell the owner.
- Rebase conflict: resolve only when obvious (two sessions each added a line: keep both),
  else `git rebase --abort` and ask.
- A structural change (layout, a skill, a script, this file) goes on a `try/<date>-<slug>`
  branch in its own worktree beside this repo, and is merged once it works. Two possible
  solutions: one `try/` branch each, compared on evidence; the agent recommends, the owner
  picks, the losing option's lesson goes into the decision record.

## Improving the system

The goal is that an agent recovers the context it needs faster and cheaper, at the same or
better accuracy. "Better" is measured: fewer files and bytes read, fewer tool calls, same
answer quality, on the same task.

- **Friction during a session:** add `- EFF<n> (priority) what was slow, what it cost, idea — from <source>`
  to WORK.md Backlog. One line, no fix yet.
- **Weekly check:** the plan offers one experiment from the `EFF` lines; results with numbers go
  in `proposals/`; the owner decides.

## Writing rules

- **Language:** notes, skills and docs in en-US. Commits in {{COMMIT_LANG}}.
- **Commits:** Conventional Commits `type(scope): subject`, short bullets in the body. Types
  `docs`, `feat`, `fix`, `chore`; scope is the folder or the item key. No AI co-author trailer.
- **Evidence:** mark facts `[verified]` (seen in code, tests, git or {{FORGE}}) or `[assumed]`.
- **Stable identifiers:** PR and issue numbers, function names; not line numbers or hashes.
- **Short:** a problem entry is 3–5 lines; long reports are their own file.
- **Header:** every long-lived doc starts with front matter (`status`, `authority`, `source`,
  `verified`, `superseded_by`, `expires`); `README.md`, `WORK.md`, `CLEANUP.md` are exempt.

## Changing these rules

Edit this file in a commit `docs(governance): …` saying what changed and why, and update the
skills that depend on the rule in the same commit. The owner approves rule changes.
