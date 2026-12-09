# A. The manager leaves the code side

## Problem

`team-forge-pr` gives the Manager a plain folder on the code side
(`{{PROJECT}}-Manager/<Feature>/`) while the same item also has a folder in the notes vault.

- "The manager" and "its folder" were ambiguous in conversation: two places, one name.
- Code sessions are denied writing the vault (so folder moves in the vault never break them), so
  the code-side Manager could not reach its own notes and shrank to a handoff folder anyway.
- Project information (issues, state, decisions, documents) belongs in a project-management
  system. The code space is a poor place to hold and read all of it.

## Proposal

**The manager lives only in the vault.** The code side has code roles only (developer,
reviewer, fixer, tester, PR preparer). Two one-way links join the sides:

```mermaid
flowchart LR
    PM["Project manager<br/>(notes vault)"] -->|"worktree request"| R["Code roles<br/>(worktrees)"]
    R -->|"status + reports"| O["Outbox<br/>&lt;Project&gt;-Outbox/&lt;Issue&gt;-&lt;Topic&gt;/"]
    O -->|"read only"| PM
    R -. "never writes" .-x PM
```

- **Worktree request (vault → code):** documents meant for users (guide pages, release lines,
  issue texts) start in the vault, where the owner reviews them. The manager then hands them
  over as a request: files, repo paths, what "done" means. From then on the worktree is the
  source; the vault copy is frozen with a first line `Snapshot <date>; source: <path>`.
- **Outbox (code → vault):** a plain folder per item, no role, no session, no skills:
    - `STATUS.md`: worktree and branch, PR, test results, blockers, open questions, the files
      below. Whoever changes something updates it.
    - Reports for the owner (review findings, test results).
    - `evidence/`: logs and screenshots copied at closeout, since worktrees get removed.
    - Not user-facing documents: those live in the worktree after the request.
- **Links run one way:** the code side never names vault paths, so the owner can move vault
  folders freely. A code role that thinks a vault note should change gives the owner the exact
  text and names the vault role that should apply it.
- **Who starts a code role:** the owner, or the vault's project manager after the owner's yes on
  its plan (role, worktree, brief with task, context and "done", allowed tools):
    - one yes covers one run; the role runs inside its worktree under that workspace's rules;
    - read-only roles first; a code-changing role edits only inside its worktree and never
      commits or pushes unless the owner says so for that run;
    - the manager records the session id, relays the role's questions to the owner and the
      answers back by resuming the session, then checks the handoff;
    - the manager never edits code itself.

## Changes in workcraft

- `workflows/team-forge-pr/ROLES.template.md`: drop the Manager row, section and folder; add an
  "Outbox" section and "Manager (vault side)"; flow diagram starts at "Project manager in the
  vault".
- `workflows/team-forge-pr/CLAUDE.template.md` and `WORKSPACE-README.template.md`: no Manager
  folder; reports go to the Outbox; the vault deny rule; who starts role sessions.
- `core/workspace/HANDOFF.template.md` → `core/workspace/OUTBOX-STATUS.template.md`.
- `core/scripts/role-skills.sh`: no `manager` role; a plain (non-git) folder only for `none`.
- `ARCHITECTURE.md`: the Outbox in the store diagram and table.
- `CHANGELOG.md` Unreleased: breaking; migration: move each Manager folder's handoff into an
  Outbox `STATUS.md`, remove the Manager folders and their memory links.

## Not adopted

- Keeping a code-side manager next to the vault manager: two homes for one role.
- Letting code roles write the vault directly: every vault reorganisation broke them.
- Copying user-facing documents into the Outbox: two copies drift; the worktree is the source.

## Not yet tested

- A code-changing role started by the manager (only a read-only reviewer has run so far).
