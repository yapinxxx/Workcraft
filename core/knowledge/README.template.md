# {{PROJECT}}-Knowledge

The **knowledge role** for {{PROJECT}}: confirmed knowledge (why things are the way they are,
what was learned) and the untracked backlog. Work in progress lives in the vault, one folder per
item, kept by that item's Manager.

Created {{TODAY}} from workcraft (`core/knowledge`).

**Start here:** [WORK.md](WORK.md) — index of items, Backlog, Done.
**Rules:** [GOVERNANCE.md](GOVERNANCE.md) — roles, what goes where, rhythm, approvals.

## Guardrails

1. **Outside the code repos.** Not inside any worktree, so no `git add` in a product repo can
   pick it up, and nothing here reaches a release.
2. **Private remote only**, if any. Every commit on `main` is pushed to it.
3. **No secrets.** Write how a credential is set, never its value.
4. **One exit, through the owner.** PR texts and issue replies are drafted here or in the vault;
   only the owner posts them.
5. **Code workspaces only point here.** No content is copied into a product repo.

## Layout

| Path | What |
|---|---|
| [WORK.md](WORK.md) | The one index of work: Active (pointing to vault folders), Backlog, Done |
| [GOVERNANCE.md](GOVERNANCE.md) | Rules: authorities, rhythm, approvals, git workflow, writing rules |
| `areas/` | A feature as it is **now**: map, decisions, known limits, resolved problems |
| `decisions/` | One file per decision, `<YYYY-MM-DD>-<slug>.md` ([template](templates/decision.md)) |
| `proposals/` | Comparisons and experiments the owner decided on |
| `skills/` | The skills that maintain this repo: resume, capture, closeout, and the worktree skill |
| [CLEANUP.md](CLEANUP.md) | Checklist for closing an item |

## The key

One key `<Issue>-<Topic>` ties an item together, e.g. `42-Nightly-Report`: the vault folder
`1. Projects/<Feature>/`, worktrees `{{PROJECT}}-Dev/42-Nightly-Report`, branches
`{{BRANCH_PREFIX}}Dev_42_Nightly_Report`. Closing an item is a search for its key.

## Lifecycle

| Stage | When | Job |
|---|---|---|
| Capture | During work, at every handoff | One line in the vault main note or WORK.md Backlog, with its source |
| Organize | An item starts | The Manager creates the vault folder and main note; one line in WORK.md Active |
| Keep current | Each step: fix → review → PR → merge | Update state and next step |
| Triage | Weekly, or per release | Each Backlog line: issue, keep, or drop |
| Close out | PR merged, issue closed | Lasting knowledge → `areas/` (and agent memory); clean up; archive the vault folder |
| Retire | A doc is no longer true | Mark it superseded or delete it (ask) |

{{FORGE}} owns the **status** of anything with an issue; this repo owns the **thinking** (why,
how, what was learned) and the untracked Backlog.
