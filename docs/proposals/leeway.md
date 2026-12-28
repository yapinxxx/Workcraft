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
| Project Knowledge, shared part | Decisions, constraints, adopted kit provenance, project facts and confirmed project workflow rules | The evidence needed to explain and reproduce project choices |
| Project Knowledge, private part | Device paths and private notes, kept on this device | Device paths can be collected again. Back up private notes that must last |
| Leeway | Generated instructions, agent links, temporary scripts and local experiments | Only what can be regenerated from durable inputs |

Workcraft provides shared defaults and templates. The Project Manager works in one
external document folder, such as a vault. Personal Dotfiles can supply device paths and
preferences when the user opts in. Without Dotfiles, the paths stay in the private part of
Project Knowledge. Keep them outside shared project records. A backup or remote for Leeway must
never be necessary for recovery.

```mermaid
flowchart TD
    P["Project settings, when supplied"] --> R["Resolve each setting"]
    K["Project Knowledge, shared part"] -->|"Confirmed rules"| R
    W["Workcraft"] -->|"Defaults and templates"| R
    D["User Dotfiles"] -.->|"Device paths, first choice"| R
    KP["Project Knowledge, private part"] -.->|"Device paths, second choice"| R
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
3. Resolve local paths in the order under "Find the device paths". Dotfiles and the private
   part supply device settings only. They cannot grant permissions, select a different
   project or create a second Manager.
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

## Keep project facts and device paths apart

| File | Holds | Shared |
| --- | --- | --- |
| `workcraft.env` in Project Knowledge | Facts that are the same on every device: name, slug, project URL, framework, workflow, main branch, forge, commit language | With the shared part |
| Device settings: `~/.config/workcraft/projects/<slug>.env`, or `private/device.env` in Project Knowledge | Real paths on this device: workspace, Leeway, Knowledge, vault, skill folders | Never |

Setup reads both files as plain `KEY=value` lines from a fixed list of keys. It never runs
them, because `workcraft.env` can come from someone else's public repo. Skills that contain
device paths are generated into Leeway, so the shared part works in any folder.

### Find the device paths

1. **Fixed file:** read `~/.config/workcraft/projects/<slug>.env`. Users with Dotfiles keep the
   real file there and link it to this place, so nobody has to search their Dotfiles.
2. **Private part of Project Knowledge:** if that file is missing or lacks a value, read
   `private/device.env`.
3. **Ask before searching:** if a value is still missing, or a saved path no longer exists, ask
   whether to search. Say which values are needed and which folders would be read. Search only
   those folders, and only after a yes. Look at names, not at file contents.
4. **Confirm the selection:** show the candidate paths and destination file. Let the user
   correct or reject each choice. Keep confirmed values in memory only.
5. **Resolve the remaining values:** explain each missing setting. Let the user enter a
   path, choose a folder or skip an optional value. If the user cancels or a required
   value is unresolved, discard the pending values without creating or changing files.
6. **Save once:** show the complete selection and destination, including manual choices.
   Ask for approval before writing. On refusal, discard the pending values. On approval,
   save the selected paths to the existing fixed file or, if absent, to
   `private/device.env`. Leave the other file untouched.

For example, a new device has no path for the vault. The agent asks to look at the folder names
in `~/Documents` and finds two vaults. It shows both, the user picks one, and only that path is
saved.

## Public and private knowledge

Knowledge is private until the owner decides to publish it. A public project can publish its
knowledge to help contributors, but a public project does not make its knowledge public. Even
then some of it stays private: real paths, private names and unreviewed notes.

- **Private part:** the `private/` folder. Git ignores it, so it stays on the device and has
  no copy elsewhere unless the owner makes one.
- **Backup:** the owner decides where private notes are backed up and does it. The Manager
  reminds them at the weekly check, and before a device change or a cleanup that would delete
  `private/`. The reminder names the files changed since the last confirmed backup, never
  their content. Without a Manager, the weekly knowledge check gives the reminder.
- **Shared part:** everything else. It never links to `private/` or repeats what is in it.
- **Before the first publication:** the owner reviews the content, and the leak check covers
  the whole Git history. Removing a private note today does not remove it from older commits.
- **After that:** new notes start in `private/` and move out after a review. Every commit runs
  the leak check, refuses files from `private/` and uses the owner's public Git identity.

## Example — an extra keyboard check

A developer tries a one-off keyboard test in Leeway. The Coordinator records the
result and links to durable evidence in the Outbox. The Manager reads that report
in the Manager folder. If the check becomes a release requirement, put the executable test
in the product repo and preserve the reason in Project Knowledge. If it remains
an experiment, discard it. A change useful across projects can enter Workcraft's
normal review process.

## Migration and acceptance

An existing Leeway may contain hand-written rules, device paths and open findings.
Treat it as valuable until its contents have been reviewed. This proposal changes
the existing layout and would require a MINOR release before 1.0.

1. Inventory a copy of the existing Leeway. Classify each item using the table above.
   Keep unresolved private findings in the Manager folder for owner review. Never infer permission
   to publish knowledge from the product's visibility.
2. Preview generation on a disposable copy. Show paths, sources and conflicts. When
   refreshing, compare generated checksums and show hand edits before replacement.
   Leave edits untouched until the owner decides whether to preserve or discard them.
3. Remove only the test copy of Leeway. Verify the product's normal build or equivalent
   operation, decision lookup and Manager-to-Outbox access without Leeway.
4. Rebuild on a different path three times: with the fixed file, with only
   `private/device.env`, and with neither. In the last case, check that nothing is searched
   without permission. Confirm one path, leave another required path unresolved and
   cancel. Verify neither settings file was created or changed. Repeat with all values
   resolved but final approval refused. On approval check that only the chosen file
   changes. Repeat with a stale path. Verify both agent entry points and confirm a repeat
   run produces no duplicate links or skills. Check that shared files contain no
   device paths or private identifiers.
5. Interrupt a refresh and verify that the previous working files can be restored.
   Compare the Project and Knowledge trees before and after. Record any unexplained
   difference as a failed check. Keep the original environment intact.

6. Force-add a file from `private/` to a test copy of Project Knowledge. The commit must
   be refused. Clone the shared part alone and check that it has no device paths.

These are proposed checks. Generator changes, any live migration and retirement of
the existing Leeway require separate implementation work.

## Not adopted

- **Knowledge inside the project repo:** the project would carry something outside its goal,
  and a fork could not send it upstream.
- **Git subtree:** it copies one repo into the other and binds them together again.
- **Git submodules:** the project would have to list the other repos, and every knowledge
  edit would need a pointer update.
- **Knowledge that is public whenever the project is public:** some of it is still private,
  such as real paths.
- **Device paths in shared knowledge:** they expose the owner's folders and break on
  another device.
- **Settings kept only in Leeway:** it can be deleted, so it cannot be the only place that
  knows how to rebuild itself.
- **Leeway written entirely by an agent:** it costs more and gives a different result each
  time. The agent asks for missing values, and a script generates the files.
- **An agent that collects paths without asking:** they describe the user's real device, so
  the user decides.

## Related designs

- [Manager and Outbox](manager-leaves-the-code-side.md) defines who writes each report.
- [Notes vault](notes-vault-workflow.md) keeps the Manager available independently of Leeway.
- [Knowledge library](knowledge-library.md) preserves project rules and their sources.
- [Agent adapters](agent-adapters.md) describes how clients use generated instructions.
