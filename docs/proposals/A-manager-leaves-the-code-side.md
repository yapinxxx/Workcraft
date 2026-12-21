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

**The project manager has one home outside the code checkouts.** A project using a notes vault
keeps that role there. Workcraft itself uses its project workspace root for the manager, with
the Git checkout and role worktrees beside the root instructions. The same handoff works in
both layouts. The developer, reviewer, fixer, tester, and PR preparer use task worktrees.
The Coordinator uses the shared Outbox worktree.

```mermaid
flowchart LR
    PM["Project manager<br/>(vault or project workspace root)"] -->|"worktree request"| R["Code roles<br/>(worktrees)"]
    R -->|"handoff reports + evidence"| C["Coordinator"]
    C -->|"organizes and records"| O["Outbox branch and worktree<br/>(project repo)"]
    O -->|"read only"| PM
    R -. "never writes" .-x PM
```

- **Worktree request (manager → code):** the brief identifies the role, worktree, starting
  revision, files or scope, what "done" means, and any approved tools. It carries the context
  the role needs without pointing into the manager's private notes. If the owner reviews a
  user-facing draft in the manager's workspace first, the worktree becomes the source once it
  receives the approved draft. Mark the retained draft `Snapshot <date>; source: <path>`.
- **Code role handoff:** each role submits its own report from its assigned task worktree. The
  report identifies the role, source worktree, branch and commit, results, evidence, and any
  questions for the project manager.
- **Coordinator:** the Coordinator collects handoffs, groups them by work item, consolidates
  duplicate findings, and flags what needs a decision. One Coordinator session at a time
  writes to the shared Outbox worktree. The project manager reads the Outbox and records
  decisions in the manager's own workspace.
- **Outbox:** the project repo has a dedicated Outbox branch and worktree, with one folder per
  item at `<Project>-Outbox/<Issue>-<Topic>/`. Each folder contains:
    - `STATUS.md`: source worktrees and revisions, PR, test results, blockers, open questions,
      and links to the handoff reports and evidence.
    - Reports submitted by the code roles, including review findings and test results.
    - `evidence/`: the logs and screenshots the manager needs, or links to durable copies.
  The Coordinator commits the handoff with the owner's approval. Before removing a task
  worktree, confirm the report and necessary evidence are recoverable from the Outbox commit
  or its durable evidence links. User-facing drafts stay in the task worktree after handoff.
- **Links run one way:** the code side never names vault paths, so the owner can move vault
  folders freely. A code role that thinks a vault note should change gives the owner the exact
  text and names the vault role that should apply it.
- **Who starts a code role:** the owner, or the project manager after the owner's yes on
  its plan (role, worktree, brief with task, context and "done", allowed tools):
    - one yes covers one run; the role runs inside its worktree under that workspace's rules;
    - read-only roles first; a code-changing role edits project files only in its assigned
      worktree. The Coordinator alone updates shared Outbox files in the Outbox worktree.
      Any commit or push requires the owner's approval for that run;
    - the manager records the session id, relays the role's questions to the owner and the
      answers back by resuming the session, then checks the handoff;
    - the manager never edits code itself.

## Changes in workcraft

- `workflows/team-forge-pr/ROLES.template.md`: describe the manager's home, the Coordinator,
  and how code roles submit handoffs to the dedicated Outbox worktree.
- Update the `team-forge-pr` workspace guide, Claude instructions, and worktree skill. Make the
  same handoff explicit in the Codex workspace instructions. Both agents receive the assigned
  role, revision, and brief when launched from a product worktree.
- Add `OUTBOX-STATUS.template.md` for `team-forge-pr`. Keep `HANDOFF.template.md` available
  for `solo-fork`, which uses it to create assignments in `tasks/`.
- Remove the `manager` mapping from `team-forge-pr` after migrating existing overlays.
  Preserve the role-linking script's existing behavior for other workflows and custom maps.
- `ARCHITECTURE.md`: the Outbox in the store diagram and table.
- Document the migration under Unreleased. Copy each legacy handoff and its evidence into the
  matching Outbox item, confirm the manager can read it, and update links before archiving the
  old Manager folder and its role links.

## Not adopted

- Keeping a code-side manager next to the vault manager: two homes for one role.
- Letting code roles write the vault directly: every vault reorganisation broke them.
- Copying user-facing documents into the Outbox: two copies drift; the worktree is the source.

## Pilot acceptance

- Start one owner-approved task that makes a small code change. Record the role, assigned
  worktree and starting revision, session ID, and acceptance check.
- Have two code roles submit reports for the same item. Verify that the Coordinator collects
  both into one Outbox item, preserves their evidence, and flags open decisions for the manager.
- Commit the handoff with the owner's approval. In the pilot, remove a task worktree and
  recover a deleted handoff file from the Outbox commit. Confirm the manager can still read
  the status, both reports, and their evidence.
- Confirm that the manager's notes remain untouched and an existing `solo-fork` project can
  still create an assignment from `HANDOFF.template.md`.

An automated pilot in a disposable repo collected developer and reviewer reports for one item
into a dedicated Outbox worktree. After removing the developer worktree, it recovered a deleted
report and its evidence from the Outbox commit. The manager's notes were unchanged, and a
`solo-fork` fixture created an assignment from its generated `HANDOFF.template.md`.

The first manager-started pilot with separate, live role sessions remains untested.
