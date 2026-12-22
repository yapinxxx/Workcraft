# The knowledge repo as a library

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
    M["Project manager<br/>(vault or project workspace)"] -->|"one file per fact"| I
    I -->|"checks, files"| L["Librarian"]
    L --> A["areas/ · decisions/ · WORK.md index"]
    L -->|"filed entry + where it went"| D["inbox/done/"]
    A -. "new commits since knowledge-read" .-> M
```

- **Three layers, each writes only its own place:**
    - manager's home: the project manager owns all work status;
    - library: lasting facts, technical and managerial at the same level;
    - code roles: worktrees and the Outbox ([the Manager handoff](manager-leaves-the-code-side.md)).
- **Shared inbox.** Code sessions and the project manager are equal contributors and write only
  into `inbox/`, one file per fact, named `<YYYY-MM-DD>-<code|manager>-<slug>.md`, with front
  matter: `from`, `key`, `issue`, `date`, `kind` (decision, problem, pitfall, constraint,
  follow-up, efficiency), `evidence` (verified or assumed), `source`. Reserve each filename
  across both `inbox/` and `inbox/done/`. If a name is taken in either directory, append a
  suffix and keep both entries. When a topic comes back because the scale, constraints, or
  evidence changed, reuse its item `key` and topic slug in a new entry. Link to the earlier
  entry or decision record and describe what changed. Cite sources the librarian is
  authorized to read.
- **Librarian setup.** When initializing a project knowledge repo from the Knowledge-System
  kit, tell the librarian where the project manager works, whether that is a vault folder or
  the project workspace root. Record the manager's home and any authorized read-only source
  locations in the project's local setup. Keep project paths out of the shared kit.
- **The librarian** is a session started in the library repo (its own role file). It runs at the
  weekly check and at closeout. It checks code entries against git and the forge, and manager
  entries against the cited, authorized source. It moves each resolved entry to `inbox/done/`
  with a closing line `filed:`, `merged into:` or `dropped:`, so every fact stays traceable. It is the
  only writer of `areas/`, `decisions/` and `WORK.md`. If setup names an authorized closeout
  source, the librarian reads it as a backstop for reasons nobody submitted.
- **Decision records hold both halves:** Context (project), Constraint (code), Decision, Source.
  Use each inbox filename as its stable identifier and link to its final `inbox/done/` path.
  If a material claim is unverified or the sources disagree, leave the entry pending and
  record what evidence is needed. If reconsideration leaves the decision in place, attach
  the new reasoning or evidence to the current record. If an approved decision replaces it,
  create the new record under the same item key, mark the old record `superseded`, and set
  its `superseded_by` link to the replacement.
- **Interrupted filing:** before adding a fact, check whether its inbox entry is already
  linked from a library record. On retry, finish moving the existing entry to `inbox/done/`
  and add its disposition. Preserve any review notes and keep one library record per decision.
- **`WORK.md` is an index** by item key and forge issue, with goals and knowledge links, and no
  status columns. Old status lines are archived once, for the manager to take over.
- **Reminder:** each product main note carries `knowledge-read: <commit>`. At resume, list
  library commits since that marker and update it after reading. A client-specific startup
  hook may show the same list. If the marker is missing or its commit is unavailable, review
  the current index before setting the marker. The weekly check is the backstop.
- **Guards:** where supported, the library's settings prevent edits to the manager's home and
  the code workspaces through the edit tool. The manager's tool rules allow writes to `inbox/`
  and protect the rest of the library. The weekly check lists workspace folders no rule covers.
- **Structural changes** to the library go on a `try/` branch in its own worktree; skill links
  point at the main copy, so a try branch changes no live skill; merging needs the owner's OK.

## Changes in workcraft

- `core/knowledge/`: `inbox/README`, `inbox/done/`, `templates/inbox-entry.md`, librarian
  instructions for Claude Code and Codex, and settings for supported tool restrictions;
  `WORK.template.md` as an index;
  `GOVERNANCE.template.md` (roles Owner, Librarian, Contributor; authority table; rhythm;
  approvals); `README.template.md`, `CLEANUP.template.md`.
- `core/skills/knowledge-capture`: writes only inbox entries.
- `core/skills/knowledge-resume`: all roles read the index and pending inbox entries. A code
  role gets current context from its approved request and Outbox `STATUS.md`. The manager
  also reads the project status in its own workspace. Report stale library records to the
  librarian.
- `core/skills/knowledge-closeout`: the librarian's skill; inbox filing in both modes; the optional
  closeout source; the check script lists pending inbox entries with age.
- Evals that expected direct writes or status fixes are rewritten to expect inbox entries.
- Pilot from a pinned revision of the standalone Knowledge-System kit. Add Workcraft's
  Outbox and role integration in Workcraft. Propose reusable record and skill changes in
  Knowledge-System after the pilot.
- Before using the kit in Workcraft's generator, test missing and incompatible kit revisions,
  existing knowledge repositories, and skill discovery for both agent entry points.

## Not adopted

- The librarian pulling from the vault by itself: the manager's reasons are only clear to the
  manager; contributors are equal sources.
- The inbox outside the library: it then needs its own repo and its own rules.
- Status in the library: two homes for one fact.
- One broad deny on the workspace plus an allow for the inbox: deny always wins.
- Deleting filed entries: the record is better for tracing.

## Pilot acceptance

- On a copy of an existing knowledge repo, inventory the live status and store it in an archive
  before switching `WORK.md` to the index. Confirm the manager can recover every open item.
- Initialize the librarian with a manager home in a project workspace and then in a vault.
  Confirm it can read the authorized sources in each setup.
- File a decision with one code entry and one manager entry. Confirm the record cites both
  entries and that the archived entries point back to the record. Repeat with a missing or
  disputed source and confirm it stays pending.
- Interrupt filing after writing the decision but before archiving its entry. On retry,
  confirm that the entry is archived and the decision appears once.
- Submit another entry with the same proposed filename after the original is archived.
  Confirm the new entry gets a distinct filename and both entries remain traceable.
- Revisit a decision after the project grows. Verify that both entries use the same item
  key. Check that a reaffirmed decision keeps its current record, and that a replacement
  leaves the old record linked as superseded.
- Check that a contributor can write to `inbox/` while the supported restricted tools prevent
  editing filed records, and that the resume reminder works with a missing or stale marker.

The first librarian run, the resume reminder, and the narrower write rules remain unverified.
