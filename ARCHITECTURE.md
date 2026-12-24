# Architecture

The goal: work on a project can stop for weeks and start again without repeating an
investigation or re-arguing a decision, even when the next session is a fresh agent.
That needs each kind of information to have **one home**, and the agent to know where it is.

## Four stores

```mermaid
flowchart LR
    subgraph Code["Code workspace (one folder per role)"]
        Repo[Product repo + worktrees]
    end
    Vault["Notes vault (PARA)<br/>work in progress"]
    Know["Knowledge repo<br/>confirmed knowledge"]
    Mem["Agent memory + skills<br/>derived copies"]
    Forge["Forge (GitHub, Gitea…)<br/>status of issues and PRs"]

    Vault -->|links to| Repo
    Vault -->|closeout| Know
    Know -->|resume| Mem
    Know -. status checked against .-> Forge
    Mem -->|names its source| Know
```

| Store | Holds | Lifetime | Authority for |
|---|---|---|---|
| **Product repo** | Code, tests, API spec, module README, user guide | As long as the product | What the code does |
| **Forge** | Issues, PRs, reviews | As long as the project | Status (store only the number elsewhere) |
| **Vault** (`1. Projects/<Feature>/`) | One folder per item: main note `<Feature>.md`, drafts, reports, evidence | While the item is active, then archived by one folder move | Work in progress |
| **Knowledge repo** | `areas/` (a feature as it is now), `decisions/`, Backlog in `WORK.md` | Long-lived | Why things are the way they are |
| **Agent memory / skills** | Rules and facts an agent needs in every session | Until wrong | Nothing: they are derived copies and name their source |

Everything else links to the authority instead of copying it. When a record and the code
disagree, the code wins and the record is corrected.

**Links run one way:** vault → repos and knowledge. Repos never link into the vault, so
archiving a vault folder breaks nothing. Knowledge content is never copied into a product repo,
so internal notes never reach a release.

## Lifecycle of one item

| Stage | Who | Where | Skill |
|---|---|---|---|
| Start: read what is known, check it against the forge | Manager | knowledge repo → vault | `knowledge-resume` |
| Work: develop → review → owner decides → fix → test → owner review → PR | Code roles | workspace worktrees | `worktree`, per-role skills |
| Record decisions, causes, pitfalls as they happen | Any role | vault main note, `decisions/` | `knowledge-capture` |
| Close out after merge: consolidate into `areas/`, backlog the rest, clean up | Manager | knowledge repo, `CLEANUP.md` | `knowledge-closeout` (Mode A) |
| Weekly check: stale records, open follow-ups, one improvement | Owner + agent | knowledge repo | `knowledge-closeout` (Mode B) |

The roles and their handoffs depend on the workflow: [workflows/](workflows/README.md)
(`team-forge-pr`, `solo-fork`).

## Why a workspace folder per role

Each code role (developer, reviewer, fixer, tester, PR preparer) works in its own git
worktree, so half-done work in one role never mixes with another, a review can never move a
working branch (it is detached), and a PR worktree can be removed after merge without touching
the developer's setup. The workspace folder itself is **not** a repo: its `README.md`,
`ROLES.md` and `CLAUDE.md` describe the checkouts and are never committed into the product.

## Living next to a project's own git

The product repo belongs to the project (a team, upstream maintainers); the workflow files are
mine. They never share commits: each kind of file has a repo with one owner, and they meet
only through folder layout and symlinks.

```
~/github-project/workcraft/          ← mine, public-safe: the methodology
            ▲ imported (@... in CLAUDE.md), never copied
            │
<Project>-Overlay/  (private git)    ← mine: this project's workflow files
   README.md ROLES.md CLAUDE.md WORKFLOW-NOTES.md project.env .workcraft
   config/ (.envrc, .vscode …)
            │ symlinked into ▼
<Project>-Project/                   ← workspace folder, NOT a repo
   README.md → overlay   CLAUDE.md → overlay   ROLES.md → overlay
   <Project>/            ← product repo (the project's git, untouched)
   <Project>-Dev/<Feature>/  …         worktrees; personal config symlinked + excluded
<Project>-Knowledge/  (private git)  ← mine: decisions, areas, backlog, the project's skills
```

- **Agent rules:** agents read `CLAUDE.md` from every parent folder of where they run, so a
  session in any worktree reads the workspace `CLAUDE.md`, which imports the agreement and the
  profile. The product repo needs no file.
- **Skills:** project skills are linked from the knowledge repo into the agent's skill folder;
  role skills are linked into each worktree and ignored by name in `.git/info/exclude`.
- **Personal config** lives in `<Overlay>/config/` and is linked into each worktree by
  `link-config.sh`, which skips any file the product repo tracks.
- **History:** the overlay and the knowledge repo keep it for my files; the product repo for the
  product. Nothing personal can reach a release.

| The product repo is… | Workflow files go | Notes |
|---|---|---|
| Owned by a team or company | Overlay + knowledge repo only | Nothing in the product repo unless the team adopts it |
| A fork of an open-source project | Overlay + knowledge repo only | Upstream never sees my workflow |
| Fully mine | Either; agent files may live in the repo (`AGENTS.md`, `.claude/`) | Private parts still stay in overlay + knowledge |

- **The team already has `AGENTS.md` / `CLAUDE.md`:** theirs is the authority for code rules;
  the workspace `CLAUDE.md` adds the workflow on top. A conflict is a `[custom]` finding, and
  the team's rule wins inside their repo.
- **A personal file must be tracked on a branch** (a build script the dev setup needs): commit it
  as a separate, additive file on personal branches only; the PR preparer drops it.

## Layers of configuration

```
core/                shared by every workflow        ─┐
workflows/<name>/    one kind of project             ─┤
profile/             personal: imported everywhere   ─┼─► project overlay: CLAUDE.md (imports)
project.env          one project's values            ─┘   + copied, filled-in templates
```

- **Imported, not copied:** `core/agreement/AGREEMENT.md` and `profile/PROFILE.md`. The
  workspace `CLAUDE.md` loads them with `@<this checkout>/...`, so a rule changed once reaches
  every project at the next session. Codex has no import syntax: `AGENTS.md` tells it to read
  the same files first.
- **Copied and filled in:** roles, workspace docs, the knowledge repo skeleton and its skills.
  These belong to the project afterwards and may grow project-specific sections. When core
  improves, compare with `diff` and port by hand.
- **Private projects** (an employer's code) keep `project.env` and every filled-in file in
  their own private places. Nothing flows from them back here except a rule rewritten in
  general terms.

## The improve loop

```
project work ──► WORKFLOW-NOTES.md   [general] / [custom]
                      │
      weekly check ───┼─► [custom]  → this project's copy only
      or project end  └─► [general] → rewritten without project details → owner approves
                                       → workcraft edit + CHANGELOG "Unreleased" → review → commit
project end ──► retro by kind of project ──► retros/ ──► the next similar project starts better
```

The rewrite step is the safety point: a lesson from a private project enters as a general rule
with its reason, never with its names. Several layers guard it, because a trade secret is
usually not a name and no word list catches it:

| Guard | Catches | Kind |
|---|---|---|
| Allow-list: only rules about how people and agents work may cross | Product behaviour, architecture, customers, security findings, numbers, plans | Rule ([crossing check](core/skills/workflow-feedback/references/crossing-check.md), part 1) |
| Review by a reader with no project context, seeing only the proposed text | Anything that lets a stranger identify the employer or learn something confidential | Judgement (part 2) |
| Owner approval of each rule, then owner review of the commit | What both of the above missed | Judgement |
| Cooling-off: an approved rule waits at least 7 days in the private overlay, then a second crossing check and a second read | Details that felt normal right after the problem | Time + judgement |
| `tools/leak-check.sh` (pre-commit): private deny-list, extended with every project's identifiers by `new-project.sh`, plus built-in patterns (internal hosts, private IPs, e-mail addresses, home paths) | Names and identifiers | Automatic |
| Pre-push hook: `leak-check.sh --history` over every commit, message and tag, and the owner's own record `git config workcraft.policy-checked <date>`; no remote until then, never the employer's servers | Anything committed by mistake reaching others | Automatic + physical limit |

Employment contracts may count even generalised know-how as the employer's. Generic
engineering practice is usually fine, but check the policy before this repo is ever published.

## Approvals, in one table

| Free | Ask the owner first | Never |
|---|---|---|
| Read anything; edit and commit own files in the knowledge repo | Any change to code, config, dotfiles or machine state | Write secrets into any file |
| Draft issue and PR texts | Commit in a product repo; push; force-push; rebase a pushed branch | Post to the forge without approval |
| Create own throwaway branches and remove them | Delete files, branches, worktrees, containers | Publish work material outside the machines the owner controls |
| | Run something that spends quota (extra agents, eval runs) | Add an AI co-author trailer |

Details: [core/agreement/AGREEMENT.md](core/agreement/AGREEMENT.md).
