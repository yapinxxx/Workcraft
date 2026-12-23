# A notes-vault workflow

## Problem

Workcraft's workflows assume a code project: a main checkout, worktrees, a knowledge repo. A
one-owner portfolio run from a PARA notes vault (several products, daily targets, reports,
intake) fits neither `team-forge-pr` nor `solo-fork`, yet once the manager leaves the code side
([proposal](manager-leaves-the-code-side.md)) it is where the managers live.

## Proposal

A standalone `notes-vault` workflow manages the portfolio and its project notes. Each product
can continue to use its existing code workflow. This proposal describes the vault
option. A project with a separate document folder for its Manager keeps that single
home. Link to the existing report instead of creating another Manager in the vault.

### Two levels of manager

```mermaid
flowchart TD
    Y(("Owner")) -->|"requests"| VM["Vault manager<br/>(1. Projects/Vault-Manager/)"]
    VM -->|"product handoff"| PM["Project manager<br/>(one per product)"]
    PM -->|"one status line per issue"| N["&lt;Product&gt;-Manager.md"]
    N -->|"read for the daily target"| VM
```

- **Vault manager:** its dedicated workspace is `1. Projects/Vault-Manager/`, alongside the
  project manager folders. The vault root remains the default entry point for the same role.
  Keeps the whole picture: intake (sort each request into a product, an area or the backlog),
  a daily target of 3–5 actions, a weekly plan, report drafts (never posted), forge intake on
  request, month-end archiving, opening new products with the owner's OK, the weekly check. Owns
  the shared notes; may edit anything, but hands product work to its project manager.
- **Project manager:** one per product, in `1. Projects/<Product>-Manager/`. Owns the product
  folder and its main note:
    - one status line per issue in a fixed shape:
      `<link> — <state> · next: <action> · waiting on: <whom> · <date>`;
    - a Releases section (each upcoming release or milestone, its date, its issues, what is left);
    - product-wide decisions with rejected alternatives, a progress line per day.
  Opens, pauses and resumes its own issues with the owner's OK. Reads other products' notes when
  a case looks similar, never changes them. Other changes outside its folder go into its
  `Proposals.md`.
- **Issue folders have no role.** They only sort the product's information: `<Issue>.md` (Topic
  with Kind, Code side and Done; Links; State; Todo; Decisions; Progress), documents per language,
  `evidence/`.
- **Evidence for owner review** — development (the code workflow's delivery check passes), testing (every
  assigned item tested and reported), investigation (the finding is handed over or confirmed),
  and documents (the owner accepts the page and any required publication step is complete).
  Only the owner confirms completion. Propose a filing destination outside Projects.
  After approval, move the issue, update links and remove it from active lists.
- **Priority and respect:** the vault manager has priority for what is shared; inside a product
  it respects the project manager. When they disagree, neither overrules: both views go to the
  owner.

### Which role a session gets

Start at the vault root or in `1. Projects/Vault-Manager/` for the vault manager. Start in
`1. Projects/<Product>-Manager/` for the assigned project's manager. Shared instructions
describe the vault-wide rules. Each manager entry point assigns its role within those rules.
Provide `CLAUDE.md` for Claude Code and `AGENTS.md` for
Codex. Check role selection from both the manager's home and a nested issue folder before
documenting deeper start locations. If a client does not load the intended instructions in
a nested folder, start from the role's home and name the issue in the brief.

### Setup in the vault

The Vault Manager works inside this repo. A Project Manager for another product
can use a nested folder in the same vault. Each has a different scope. Start both
clients at each home and verify that a project issue selects the Project Manager
without replacing the Vault Manager's intake rules.

The role setup in #7 covers Manager placement and client links. The full vault
workflow below, including its own lifecycle skills, still needs a pilot.

- Keep the Manager entry point and its issue notes in the vault. The workspace and
  [Leeway](leeway.md) may supply shortcuts. Removing either shortcut must leave the
  same Manager accessible. Only the Coordinator writes the Outbox. The Project Manager
  reads it and records current status, the next action and blockers in the vault.
- Keep confirmed project rules in Project Knowledge. Generate temporary skills and
  optional client links in Leeway. Import personal preferences only when requested.
- Configure the vault's tool restrictions at the scope each client applies throughout the
  vault. Test nested folders for coverage of deletions, pushes, and edits to product checkouts.
- Keep shared state in the notes. Treat agent memory and session storage as client-specific.
  A client-specific closeout hook may record the session ID and link in the role's home after
  its behavior is verified. Keep the client's own session files in place.
- Use Git history for recovery. Record whether a boundary is enforced by tool permissions,
  by the filesystem, or by role instructions so the owner can tell what each check proves.

### Skills

`vault-resume` (read the index, the product notes, the backlog, each item's Outbox `STATUS.md`
and the knowledge library), `vault-capture` (record as things happen), `vault-closeout`
(results written, start folder clean; at an item's Done, lasting reasons go to the knowledge
library's inbox, see [The knowledge repo as a library](knowledge-library.md)).

## Files in workcraft

`workflows/notes-vault/` owns the vault setup guide, role entry points, note templates, and
`vault-resume`, `vault-capture`, and `vault-closeout`. Give it a vault-specific bootstrap
path with a dry run and a repeatable setup that preserves existing notes and entry points.
The existing `new-project.sh` requires a code checkout name, a forge, and a knowledge repo.
Keep those requirements for the code workflows and give the vault setup only the inputs it
uses. A vault may link an existing knowledge library when [the library design](knowledge-library.md) is available.

## Not adopted

- A third level, one manager per issue: a second level inside a product added priority rules
  between the two and many role files to keep in step with their template, while one manager per
  product was always enough on the code side.
- One manager per product only, without a vault manager: nobody owns the daily target, intake
  and cross-product view.
- Worktrees for parallel manager sessions: a vault has no code, and the notes app sees one copy.

## Pilot acceptance

- In a disposable vault, preview and run setup twice. Verify that notes and existing entry
  points are preserved and that setup works without a product checkout or a forge.
- Check the vault root, the dedicated vault manager folder, a project manager folder, and
  a nested issue folder. Codex has loaded the intended role at all four locations in one
  existing vault. Repeat for Claude Code and verify the write restrictions separately.
- For one full week, route intake, update both project status notes, and run the weekly check.
  Confirm that shared tasks stay visible and that the vault manager can build the weekly
  plan from the project managers' notes. The full-week trial remains open.
