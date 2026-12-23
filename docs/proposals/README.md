# Workcraft architecture proposals

Review the architecture, examples and acceptance checks for five
proposals. The diagrams describe the intended behavior. Implementation, live pilots
and migration belong in follow-up changes.

| Proposal | Owns | Breaking change |
| --- | --- | --- |
| [Manager and Outbox](manager-leaves-the-code-side.md) | Code-side reports and handoff recovery | Yes |
| [Notes vault](notes-vault-workflow.md) | One Project Manager per project, intake and active issues | New workflow |
| [Knowledge library](knowledge-library.md) | Evidence review and durable decisions | Yes |
| [Leeway](leeway.md) | Disposable assistance, project settings and regeneration | Yes |
| [Agent adapters](agent-adapters.md) | Shared actions and client-specific instructions | Yes |

## One place to review progress

For a team project, choose one Manager home outside the code workspace. A vault lets
the owner review reports alongside planning notes. A standalone document folder
works when the owner uses another document tool. The owner can read the latest
summary without opening a worktree. Both setups read the Coordinator’s Outbox.
The example below uses the vault. In a standalone setup the owner goes directly
to the Project Manager.

## Decide where each role works

A role defines responsibilities and skills. A workflow supplies defaults. The project
chooses the home for each role. The client adapter translates the same assignment
into local instructions and skill links. Changing clients never changes authority.

| Workflow | Manager | Other roles |
| --- | --- | --- |
| Team | The owner selects an external folder at setup. A project folder inside a vault is one option. | Use the assigned worktrees for now. Explicit role homes take precedence. |
| Notes vault | The vault itself is the project. Its Manager starts at the repository root or an assigned folder within it. | Keep project handoffs distinct from vault-wide intake. |
| Solo fork | The owner coordinates directly. | Keep the selected worktrees and upstream safeguards. |

For example, a vault can host its own Manager at the root and a keyboard
project's Manager under Projects. Those are different responsibilities for
different projects. Neither requires a second copy of a report.

Keep the placement decision in private project settings and confirmed intent in
Project Knowledge. Resolve device paths through Dotfiles if needed. Leeway can
rebuild shortcuts. Removing it must leave the role, its home and its evidence intact.
See [client adapters](agent-adapters.md) for the setup and review checks.

## Follow one request

```mermaid
flowchart TD
    U["Owner"] --> V["Vault Manager"]
    V --> M["Project Manager in vault"]
    M -->|"Approved brief and item ID"| R["Code roles in worktrees"]
    R -->|"Revision, findings and evidence"| C["Coordinator"]
    C -->|"Only writer"| O["Outbox"]
    O -->|"Manager reads status"| M
    M -->|"Reason for decision"| I["Knowledge Inbox"]
    R -->|"Technical constraint"| I
    I --> L["Librarian"]
    L --> K["Project Knowledge"]
    K -->|"Confirmed workflow rules"| H["Leeway"]
    A["Agent adapters"] --> H
    H -.->|"Optional assistance"| R
```

For example, the Manager in the vault requests a keyboard check for item K-17.
The tester reports a revision and a failed case. The Coordinator records both in
the Outbox under K-17. The Manager reads the report and asks the owner whether the
check should become a release requirement. The Librarian verifies the decision
against the technical evidence. The Manager keeps the issue open until the owner
confirms completion and approves its destination outside Projects.

If the Outbox is unavailable, the Manager records the last verified revision and
the missing evidence. A workspace session cannot take over the Manager role.
Leeway can be rebuilt independently of this handoff.

## Compatibility checks for incoming changes

Use these checks when bringing in an older branch. A clean Git merge alone cannot
show whether the instructions still describe the intended workflow.

- Register a fictional private identifier from outside the Workcraft checkout.
  With a custom Git deny-list, verify the scanner rejects that identifier and
  accepts a clean file. Repeat with an environment override. Check that neither
  private list appears in the tracked files.
- Start a new issue. Confirm the selected Manager home matches the workflow and is unique.
- Follow one revision from the code roles to the Coordinator’s Outbox. Verify that
  the Manager can read the report and that only the Coordinator updates the Outbox.
- Recover a decision from Project Knowledge. Keep the current issue status with the Manager.
- Regenerate Leeway on a copy without personal Dotfiles. Keep explicit settings,
  recover confirmed project rules and use defaults for unspecified options.
- Verify that a successful check requests owner review. Only the owner confirms
  completion and approves where to file the issue.

Record any mismatch in the review and adapt or omit the conflicting instructions.
For a device migration, keep the source branches until both devices agree on the revisions.

## Four kinds of work to learn from

| Kind of work | What it exercises | Evidence to collect |
|---|---|---|
| Workcraft maintenance | Maintain the framework with a Project Manager in the vault and separate Maintainer and Reviewer worktrees. | Follow one framework change from a brief through implementation, review, and integration. |
| Knowledge-System maintenance | Maintain the reusable kit and adopt a pinned revision in a separate project knowledge repo. | Verify the generated records, skill discovery, and a capture and closeout cycle. Record what an upgrade needs to preserve. |
| Code project | Deliver a change with the existing [team-forge-pr or solo-fork workflow](../../workflows/README.md). | Follow one real assignment through the worktree, review, delivery, and handoff. |
| Notes vault | Manage portfolio intake and active notes through the proposed `notes-vault` workflow. | Follow a request from the Vault Manager to a Project Manager, then check the result during the weekly review. |

Record findings in the workspace that observed them. Where one change affects several kinds of
work, compare their evidence before proposing a shared rule.

## Rollout

1. Pilot **The manager leaves the code side** in one project that already has a manager home.
   Run one approved code-changing assignment and have the Coordinator collect its handoffs
   in the dedicated Outbox worktree. Verify recovery before removing the old Manager folder.
2. Pilot **A notes-vault workflow** as a standalone workflow. The vault hosts the manager while
   the product still uses `team-forge-pr` or `solo-fork` for its code. Check a full week of
   intake, project status, and weekly closeout before shipping the vault setup.
3. Pilot **The knowledge repo as a library** on a copy of an existing knowledge repo. Initialize
   the librarian with the manager's location, file a decision from both contributors, rerun the
   librarian, and compare the new index and status archive with the originals.

4. Pilot **Leeway** on a copy with and without project settings and personal Dotfiles.
   Verify the same Manager can still read the Outbox after deleting the helper.
5. Pilot **agent adapters** with the same assignment in each supported client. Compare
   the selected rules, allowed actions and evidence against the brief.

Workcraft’s previous workspace-root Manager is a migration case. Verify the vault
handoff before retiring any legacy entry point. These pilots still need evidence.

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
