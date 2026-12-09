# B. A notes-vault workflow

## Problem

Workcraft's workflows assume a code project: a main checkout, worktrees, a knowledge repo. A
one-owner portfolio run from a PARA notes vault (several products, daily targets, reports,
intake) fits neither `team-forge-pr` nor `solo-fork`, yet after proposal A it is where the
managers live.

## Proposal

A third workflow, `workflows/notes-vault/`, for documents, not code.

### Two levels of manager

```mermaid
flowchart TD
    Y(("Owner")) -->|"requests"| VM["Vault manager<br/>(vault root, the default)"]
    VM -->|"product work, usually as a subagent"| PM["Project manager<br/>(one per product)"]
    PM -->|"one status line per issue"| N["&lt;Product&gt;-Manager.md"]
    N -->|"read for the daily target"| VM
```

- **Vault manager:** the default role at the vault root and in any folder without a manager.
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
- **Kind sets "done":** development (the PR is merged), testing (every assigned item tested and
  reported), investigation (the finding is handed over or confirmed), documents (the document PR
  is merged and the page filled).
- **Priority and respect:** the vault manager has priority for what is shared; inside a product
  it respects the project manager. When they disagree, neither overrules: both views go to the
  owner.

### Which role a session gets

The folder a session starts in decides it: the nearest `.claude/CLAUDE.md` at or above that
folder (parent role files load at every depth). A product folder → its project manager; only the
vault root → the vault manager.

### Setup: a private overlay outside the vault

- Role files, skills, templates, settings and the workflow notes live in a private overlay repo
  next to the vault, linked into the vault's `.claude/`. Sessions started anywhere in the vault
  get rules.
- Only the vault-root `settings.local.json` applies in every subfolder, so deny rules and hooks
  live there: deny deleting files, pushing, and editing the code workspace.
- Agent memory is keyed by git repo, so it is already one shared folder for the whole vault.
- Session records are kept per start folder; a SessionEnd hook moves each record to its role's
  home (the product folder or the vault root), so lazy starts in subfolders don't scatter them.
- Safety: git history is the safety net. A strict edit guard was more than a notes vault needs;
  block only deletes, pushes and the code workspace.

### Skills

`vault-resume` (read the index, the product notes, the backlog, each item's Outbox `STATUS.md`
and the knowledge library), `vault-capture` (record as things happen), `vault-closeout`
(results written, start folder clean; at an item's Done, lasting reasons go to the knowledge
library's inbox, see proposal C).

## Files in workcraft

`workflows/notes-vault/`: `README.md`, `CLAUDE.template.md` (shared rules + vault manager),
`templates/project-manager.md`, `templates/issue-note.md`, `skills/vault-{resume,capture,closeout}`,
`tools/gather-session.sh`, `settings.template.json`. `workflows/README.md` lists it.

## Not adopted

- A third level, one manager per issue: a second level inside a product added priority rules
  between the two and many role files to keep in step with their template, while one manager per
  product was always enough on the code side.
- One manager per product only, without a vault manager: nobody owns the daily target, intake
  and cross-product view.
- Worktrees for parallel manager sessions: a vault has no code, and the notes app sees one copy.

## Not yet tested

- A full week with both levels; the per-product PARA folders (Areas, Resources, Archives named
  after the product), introduced gradually.
