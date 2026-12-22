---
name: {{SLUG}}-knowledge-capture
description: Record {{PROJECT}} engineering knowledge at the moment it appears — a design decision, a problem with its cause and fix, a review or test finding, an environment trap, or a follow-up idea — into the {{PROJECT}} knowledge repo or the item's vault note. Use whenever, during {{PROJECT}} work, a decision is made or a rejected alternative is discussed, a bug's root cause is found, a review or test reports something, the owner says "remember this", "note this", "record why", or a role hands off (fix → review → PR → test), even if the knowledge repo is not named. Keeps entries short, sourced, and marked verified or assumed.
---

# Capture {{PROJECT}} knowledge during work

Knowledge is cheapest to record when it happens and most expensive to rediscover. Capture is
small and frequent; consolidation happens later in `{{SLUG}}-knowledge-closeout`.

Two places, by kind:

- **Work in progress** → the external issue record. References to a vault note below
  mean the document chosen by the Manager or owner. In team-forge-pr, only the
  Manager updates it. Code roles submit evidence through the Coordinator.
- **Confirmed knowledge** → this repo: `{{KNOWLEDGE}}/`.

## What to capture, and where

| What happened | Record it as | Where |
|---|---|---|
| A choice someone may question later | **Decision** (`templates/decision.md`) | `decisions/<YYYY-MM-DD>-<slug>.md`, linked from the vault main note |
| A problem whose cause took effort to find | **Problem**: symptom → cause → fix → how verified → PR | vault main note (moved to the area note at closeout) |
| An environment or tool trap, worked around | **Pitfall**, one line with the workaround | vault main note |
| Something to improve later | **Backlog line**: `- [area] what (priority) — from <key>, source` | `WORK.md` Backlog |
| This knowledge system was slow or clumsy | **EFF line** | `WORK.md` Backlog, Knowledge role |
| A handoff between roles | One dated line with the PR/issue number and where the report is | vault main note progress log |

Write a decision record only when a reasonable engineer could ask "why didn't we do X instead?".
Name it by date and slug, never a running number (parallel sessions would collide); if the name
exists, add `-2`.

## How to write an entry

- **Mark evidence:** `[verified]` when seen in code, a test run, git or {{FORGE}}; `[assumed]` otherwise.
- **Name the source:** function and file names, PR/issue numbers, test names, report paths —
  stable identifiers, not line numbers or commit hashes.
- **Record rejected alternatives** with the reason; that part is lost most often.
- **Status, not copies:** store PR/issue numbers; the state lives in {{FORGE}}.
- **Roles, not names.** Identifiers (branches, paths) stay as they are.
- **Short:** a problem entry is 3–5 lines; long reports are their own file in the vault folder.

Example:

```
- Problem [verified]: the CSV export dropped its last row.
  Cause: CsvWriter.flush() was never called after the final row.
  Fix: export() closes the writer in a finally block (#42).
  Verified: TestExport_LastRowWritten fails before, passes after.
```

## After writing

- If the issue record is missing, ask the Manager or owner for the assignment.
  Keep the evidence with the handoff until the issue is identified.
- Vault files are not committed here. Changes in this repo are saved as in
  [Saving knowledge changes](../{{SLUG}}-knowledge-resume/SKILL.md#saving-knowledge-changes).
- Links run one way: vault → repos. Never link from a product repo into the vault.
- Say in one line what was recorded and where, so the owner can correct it.

## Boundaries

- Never write secrets; write how they are set.
- Never copy these notes into a product repo; only the owner posts PR texts and issue replies.
