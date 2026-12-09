# C. The knowledge repo as a library

## Problem

The knowledge repo was used as a notebook and a status board at once:

- its work index repeated the managers' status and drifted from it;
- several sessions wrote its records directly, with nobody checking them;
- a skill told code sessions to write the notes vault;
- the manager's reasons were mostly missing, so a decision record held the code constraint but
  not why the project chose it. Without the manager's side a design problem can't be judged;
  without the code side the real constraints get forgotten.

## Proposal

The knowledge repo is a **library**: the project's long-term memory, with both halves of every
story, and no work status.

```mermaid
flowchart LR
    C["Code sessions"] -->|"one file per fact"| I["inbox/"]
    M["Project manager<br/>(notes vault)"] -->|"one file per fact"| I
    I -->|"checks, files"| L["Librarian"]
    L --> A["areas/ · decisions/ · WORK.md index"]
    L -->|"filed entry + where it went"| D["inbox/done/"]
    A -. "new commits since knowledge-read" .-> M
```

- **Three layers, each writes only its own place:**
    - notes vault: the project manager owns all work status;
    - library: lasting facts, technical and managerial at the same level;
    - code roles: worktrees and the Outbox (proposal A).
- **Shared inbox.** Code sessions and the project manager are equal contributors and write only
  into `inbox/`, one file per fact, named `<YYYY-MM-DD>-<code|manager>-<slug>.md`, with front
  matter: `from`, `key`, `issue`, `date`, `kind` (decision, problem, pitfall, constraint,
  backlog, efficiency), `evidence` (verified or assumed), `source`.
- **The librarian** is a session started in the library repo (its own role file). It runs at the
  weekly check and at closeout; it checks each entry (code entries against git and the forge,
  manager entries against the cited vault note), files it, and moves it to `inbox/done/` with a
  closing line `filed:`, `merged into:` or `dropped:`, so every fact stays traceable. It is the
  only writer of `areas/`, `decisions/` and `WORK.md`. At closeout it also reads the vault once,
  as a backstop for reasons nobody dropped.
- **Decision records hold both halves:** Context (project), Constraint (code), Decision, Source.
- **`WORK.md` is an index** by item key and forge issue, with goals and knowledge links, and no
  status columns. Old status lines are archived once, for the manager to take over.
- **Reminder:** each product main note carries `knowledge-read: <commit>`; a SessionStart hook in
  the vault overlay lists library commits since that marker; the manager updates it after
  reading. The weekly check is the backstop.
- **Guards:** the library's settings deny editing the vault and the code workspaces (a light
  guard: the edit tool, not the shell). The vault's deny on the code workspace becomes narrower
  rules so the manager can write `inbox/` and nothing else (deny always beats allow). The weekly
  check lists workspace folders no rule covers.
- **Structural changes** to the library go on a `try/` branch in its own worktree; skill links
  point at the main copy, so a try branch changes no live skill; merging needs the owner's OK.

## Changes in workcraft

- `core/knowledge/`: `inbox/README`, `inbox/done/`, `templates/inbox-entry.md`, a librarian
  `CLAUDE.template.md`, `settings.template.json`; `WORK.template.md` as an index;
  `GOVERNANCE.template.md` (roles Owner, Librarian, Contributor; authority table; rhythm;
  approvals); `README.template.md`, `CLEANUP.template.md`.
- `core/skills/knowledge-capture`: writes only inbox entries.
- `core/skills/knowledge-resume`: reads pending inbox entries, the Outbox `STATUS.md` and the
  vault main note (read only); reports stale records instead of fixing them.
- `core/skills/knowledge-closeout`: the librarian's skill; inbox filing in both modes; the vault
  backstop; the check script lists pending inbox entries with age.
- Evals that expected direct writes or status fixes are rewritten to expect inbox entries.
- Knowledge-System `kit/`: the same change, or a pointer to workcraft (open question 2).

## Not adopted

- The librarian pulling from the vault by itself: the manager's reasons are only clear to the
  manager; contributors are equal sources.
- The inbox outside the library: it then needs its own repo and its own rules.
- Status in the library: two homes for one fact.
- One broad deny on the workspace plus an allow for the inbox: deny always wins.
- Deleting filed entries: the record is better for tracing.

## Not yet tested

- The first librarian run; the vault-side hook and narrower deny rules are not built yet.
