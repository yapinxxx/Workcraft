# Proposals: managers and the knowledge library (draft)

Three design changes found while running workcraft on a team project with a notes vault. They
are drafts for review, not yet in `core/` or `workflows/`. Each one can be reviewed and merged on
its own; together they make the next MINOR release (breaking before 1.0: projects redo part of
their setup).

| | Proposal | Breaking | Touches |
|---|---|---|---|
| A | [The manager leaves the code side](A-manager-leaves-the-code-side.md) | yes | `workflows/team-forge-pr/`, `core/workspace/`, `ARCHITECTURE.md` |
| B | [A notes-vault workflow](B-notes-vault-workflow.md) | no (new) | new `workflows/notes-vault/` |
| C | [The knowledge repo as a library](C-knowledge-library.md) | yes | `core/knowledge/`, `core/skills/knowledge-*`, Knowledge-System `kit/` |

Reading order: A, then B (it hosts the manager A moves out), then C (it uses both).

## Status

- Trial in progress in one team project; not yet held up for long. See "Not yet tested" in
  each proposal.
- Harvest rule still applies before anything reaches `core/`: rewrite, leak-check, crossing
  check, a no-context reader, 7 days of cooling-off, a second check.

## Open questions

1. Is a notes vault a third workflow next to `team-forge-pr` and `solo-fork`, or a part of one?
2. One source for the knowledge kit: workcraft `core/knowledge` (proposed), with
   Knowledge-System keeping the design guide and pointing here; or the other way round?
3. Should these move into `core/` and `workflows/` only after a first librarian run and a
   manager-started code role have worked?
