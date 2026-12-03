# Changelog

A project records the version it started from (in its `WORKFLOW-NOTES.md` header), so it can see
what changed in workcraft since. Versions are git tags `vMAJOR.MINOR.PATCH`:

- **MAJOR:** a change that makes projects redo their setup (layout, placeholder names).
- **MINOR:** a new workflow part or rule (skill, script, agreement rule).
- **PATCH:** wording, fixes, clarifications.

**When to tag:** a tag is a release a project can adopt, not a mark on every commit. Changes
collect under *Unreleased*; tag when a coherent batch is finished and tested, or right before a
project adopts or updates (so it records a release, not a hash).

**Before 1.0:** while the version starts with `0.`, the design is still settling and a breaking
change bumps MINOR. `1.0.0` comes when the first real project has run on workcraft and it held
up; from then on a breaking change bumps MAJOR.

Harvested findings are added under **Unreleased** with where they came from, as a kind of
project, never a name.

## Unreleased

- docs: architecture diagram (Mermaid) in both guides; plus a standalone illustrated
  `docs/architecture.svg` and `docs/architecture.fs-TW.svg` (icons, notes, the improve loop) for readers who only want the picture.

- docs: `docs/GUIDE.md` and `docs/GUIDE.fs-TW.md`, how to set up workcraft, start a project, work
  with it daily, run the improve loop and update a project.
- profile: `explain-fs-tw` skill (mirror the en-US text, Taigi not Mandarin, MOE Hanji) with a
  Mandarin → Taigi word list; `tools/fs-tw-check.sh` flags Mandarin-only words outside code.

- tools: script tests (`tools/test/run.sh`, each test in a temp HOME) for new-project, role-skills,
  link-config, leak-check, knowledge_check, the eval fixture, and a template/skill lint; skill
  evals in `claude plugin eval` format under `core/skills/*/evals/`, run against a seeded example
  fixture by `tools/evals/run.sh` (dry run unless `--yes`).

- workflows: several workflows. `core/` keeps what every workflow shares; `workflows/team-forge-pr/`
  holds the team roles, workspace docs and PR worktree skill; new `workflows/solo-fork/` for one
  person on a fork of an upstream project (coordinator with task records, isolated issue
  worktrees, pinned review and test checkouts, upstream reference). `project.env` picks one with
  `WORKFLOW=`. Breaking: layout and a new required value (allowed below 1.0).

- core: overlay repo per project. `new-project.sh` writes the workspace files, `WORKFLOW-NOTES.md`,
  `project.env`, `.workcraft` (adopted version) and `config/` into a private overlay repo
  (`OVERLAY=`) and symlinks them into the workspace; the product repo is never touched.
  ARCHITECTURE explains how the files sit next to a project's own git.

## v0.1.0 — 2026-12-03

First version.

- core: working agreement (11 rules), six roles and their flow, one-folder-per-role workspace,
  knowledge repo skeleton, skills `worktree`, `knowledge-resume`, `knowledge-capture`,
  `knowledge-closeout`, scripts `new-project.sh`, `role-skills.sh`, `link-config.sh`.
- The improve loop: `WORKFLOW-NOTES.md` per project, `workflow-feedback` skill (note, sort,
  apply custom, harvest general, retro at the project's end), harvest offered in the weekly check.
- tools: `leak-check.sh` with a deny-list outside the repo, run by the pre-commit hook.
- profile: language, deliverable and commit preferences; README states why the repo exists and
  how it is used.
- Origin: rules and roles extracted from a team product project with reviewed PRs, rewritten
  without project details.
