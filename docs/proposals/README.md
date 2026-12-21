# Proposals: managers and the knowledge library (draft)

Three proposed changes grew out of a team project with a notes vault. The drafts can be
reviewed separately. The rollout below keeps the existing workflows usable while the new
handoffs are tested. Adopting the manager handoff or the knowledge library requires migration
and a MINOR release before 1.0.

| | Proposal | Breaking | Touches |
|---|---|---|---|
| A | [The manager leaves the code side](A-manager-leaves-the-code-side.md) | yes | `workflows/team-forge-pr/`, `core/workspace/`, `ARCHITECTURE.md` |
| B | [A notes-vault workflow](B-notes-vault-workflow.md) | no (new) | new `workflows/notes-vault/` |
| C | [The knowledge repo as a library](C-knowledge-library.md) | yes | `core/knowledge/`, `core/skills/knowledge-*`, Knowledge-System `kit/` |

Reading order: A, then B (it hosts the manager A moves out), then C (it uses both).

## Four kinds of work to learn from

| Kind of work | What it exercises | Evidence to collect |
|---|---|---|
| Workcraft maintenance | Maintain the framework with a Project Manager at the workspace root and separate Maintainer and Reviewer worktrees. | Follow one framework change from a brief through implementation, review, and integration. |
| Knowledge-System maintenance | Maintain the reusable kit and adopt a pinned revision in a separate project knowledge repo. | Verify the generated records, skill discovery, and a capture and closeout cycle. Record what an upgrade needs to preserve. |
| Code project | Deliver a change with the existing [team-forge-pr or solo-fork workflow](../../workflows/README.md). | Follow one real assignment through the worktree, review, delivery, and handoff. |
| Notes vault | Manage portfolio intake and active notes through the proposed `notes-vault` workflow. | Follow a request from the Vault Manager to a Project Manager, then check the result during the weekly review. |

Record findings in the workspace that observed them. Where one change affects several kinds of
work, compare their evidence before proposing a shared rule.

## Rollout

1. Pilot **The manager leaves the code side** in one project that already has a manager home.
   Run one approved code-changing assignment and have the Coordinator collect its handoffs
   in the dedicated Outbox worktree. Verify recovery before removing the old Manager folder.
2. Pilot **A notes-vault workflow** as a standalone workflow. A vault can host the manager while
   the product still uses `team-forge-pr` or `solo-fork` for its code. Check a full week of
   intake, project status, and weekly closeout before shipping the vault setup.
3. Pilot **The knowledge repo as a library** on a copy of an existing knowledge repo. Initialize
   the librarian with the manager's location, file a decision from both contributors, rerun the
   librarian, and compare the new index and status archive with the originals.

The role split already has a small local Workcraft example: a Project Manager at the workspace
root, a separate Git checkout, and Maintainer and Reviewer worktrees. That verifies the folder
layout. The manager-started code assignment, week-long vault trial, and first real librarian run
still need evidence. Each proposal lists its acceptance checks.

The harvest rule still applies before a change enters `core/`. Rewrite it, leak-check it,
run the crossing check, get a no-context review, allow seven days of cooling-off, then check
again.

## Knowledge template source

Use the standalone Knowledge-System kit as the proposed template source for new Workcraft
knowledge repositories. Keep Workcraft-specific skills and integration rules in Workcraft.
The initial pilot can copy the kit manually to check that its records and skills work in a
vault-only project.

For a future generator, take a local Knowledge-System checkout and an explicit revision.
Validate the kit in a dry run, record the source revision in the generated repo, and preserve
existing files on reruns. Existing projects keep their adopted kit until they opt into a
migration. Keep the bundled generator available during the trial.
