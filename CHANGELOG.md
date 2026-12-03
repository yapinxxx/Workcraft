# Changelog

A project records the version it started from (in its `WORKFLOW-NOTES.md` header), so it can see
what changed in workcraft since. Versions are git tags `vMAJOR.MINOR.PATCH`:

- **MAJOR:** a change that makes projects redo their setup (layout, placeholder names).
- **MINOR:** a new workflow part or rule (skill, script, agreement rule).
- **PATCH:** wording, fixes, clarifications.

Harvested findings are added under **Unreleased** with where they came from, as a kind of
project, never a name.

## Unreleased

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
