# Leeway

Leeway gives a project room to try a different way of working. The name comes from
the Taigi idea of 冗, leaving enough room to adapt. A temporary exception can help
someone finish a task without changing the shared workflow.

**Deletion test.** Remove Leeway from a copy of the project. The product must still
work, the Manager must still find the Coordinator's Outbox, and the team must still
be able to recover its decisions. Rebuilding Leeway restores essential assistance.
An experiment can disappear.

## Three parts of a project

| Part | What belongs here | What survives a rebuild |
| --- | --- | --- |
| Project repo | Product source, design, tests and delivery history | All product work, including tests required for release |
| Project Knowledge | Decisions, constraints, adopted kit provenance and confirmed project workflow rules | The evidence needed to explain and reproduce project choices |
| Leeway | Generated instructions, agent links, temporary scripts and local experiments | Only what can be regenerated from durable inputs |

Workcraft provides shared defaults and templates. The Project Manager works in one
external document folder, such as a vault. Personal Dotfiles can supply device paths and preferences when the user opts
in. Keep those paths outside shared project records. A backup or remote for Leeway
must never be necessary for recovery.

```mermaid
flowchart TD
    P["Project settings, when supplied"] --> R["Resolve each setting"]
    K["Project Knowledge"] -->|"Confirmed rules"| R
    W["Workcraft"] -->|"Defaults and templates"| R
    D["User Dotfiles"] -.->|"Optional device preferences"| R
    R --> L["Leeway"]
    L -.->|"Tools and shortcuts"| A["Project worktrees"]
    L -.->|"Lookup assistance"| K
    A --> C["Coordinator"]
    C --> O["Outbox"]
    O -->|"Read only"| M["Project Manager in external folder"]
```

## Resolve settings one at a time

1. Honor an explicit, valid project setting in the format the project already uses.
   A project can supply a settings file or documented instructions. Read configuration
   as data. Never execute instructions or shell expressions from an imported file.
2. For an omitted project-specific value, use a confirmed Project Knowledge record
   when available. Check its project identity and whether it was superseded. A generic
   option with no recorded preference takes the Workcraft default.
3. Resolve local paths from the current checkout or user-supplied locations. Import
   optional Dotfiles only for device preferences. They cannot grant permissions,
   select a different project or create a second Manager.
4. Preview the value and source of each selection. Flag invalid or contradictory inputs
   separately from omissions. If a required destination or permission remains uncertain,
   stop the affected operation and request confirmation. Leave other projects untouched.

| Example input | Expected result |
| --- | --- |
| The project selects `solo-fork`. | Keep that workflow during regeneration. |
| No settings file exists. Project Knowledge records a required review step. | Restore the step and show the source record. Use defaults for other optional settings. |
| Neither source specifies a handoff template. | Render the default template for the selected workflow. |
| Two locations claim to be the project's Outbox. | Report both candidates. Wait for confirmation before using either. |

The adopted Knowledge-System kit version comes from import evidence. A revision
selected for comparison cannot prove which files were installed. Keep the import record
even if Leeway is removed. A rebuild uses the adopted version. An upgrade needs a
separate preview and decision.

## Example — an extra keyboard check

A developer tries a one-off keyboard test in Leeway. The Coordinator records the
result and links to durable evidence in the Outbox. The Manager reads that report
in the Manager folder. If the check becomes a release requirement, put the executable test
in the product repo and preserve the reason in Project Knowledge. If it remains
an experiment, discard it. A change useful across projects can enter Workcraft's
normal review process.

## Migration and acceptance

The current Overlay may contain hand-written rules, device paths and open findings.
Treat it as valuable until its contents have been reviewed. This proposal changes
the existing layout and would require a MINOR release before 1.0.

1. Inventory a copy of the old Overlay. Classify each item using the table above.
   Keep unresolved private findings in the Manager folder for owner review. Never infer permission
   to publish knowledge from the product's visibility.
2. Preview generation on a disposable copy. Show paths, sources and conflicts. When
   refreshing, compare generated checksums and show hand edits before replacement.
   Leave edits untouched until the owner decides whether to preserve or discard them.
3. Remove only the test copy of Leeway. Verify the product's normal build or equivalent
   operation, decision lookup and Manager-to-Outbox access without Leeway.
4. Rebuild on a different path without Dotfiles, then with optional preferences.
   Check the cases above, verify both agent entry points and confirm that a repeat
   run produces no duplicate links or skills. Check that shared files contain no
   device paths or private identifiers.
5. Interrupt a refresh and verify that the previous working files can be restored.
   Compare the Project and Knowledge trees before and after. Record any unexplained
   difference as a failed check. Keep the original environment intact.

These are proposed checks. Generator changes, any live migration and retirement of
the old Overlay require separate implementation work.

## Related designs

- [Manager and Outbox](manager-leaves-the-code-side.md) defines who writes each report.
- [Notes vault](notes-vault-workflow.md) keeps the Manager available independently of Leeway.
- [Knowledge library](knowledge-library.md) preserves project rules and their sources.
- [Agent adapters](agent-adapters.md) describes how clients use generated instructions.
