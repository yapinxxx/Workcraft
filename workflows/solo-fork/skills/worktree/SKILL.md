---
name: {{SLUG}}-worktree
description: Manage the {{PROJECT}} worktrees under {{WORKSPACE}} (solo-fork workflow) - add an isolated issue worktree, set up a detached review or test checkout at a pinned commit, sync the fork with upstream, integrate a finished issue into the main line, prepare an optional upstream contribution, and remove, move or rename a worktree. Use when the user asks to create, list, sync, integrate, clean up, move or rename a {{PROJECT}} worktree or branch.
---

# {{PROJECT}} worktree management (solo-fork)

Paths are relative to `{{WORKSPACE}}`. Run git commands from `{{MAIN_CHECKOUT}}/` (owns the
linked worktrees). Layout and roles: the workspace `README.md` and `ROLES.md`.

## Ground rules

- **Ask first** before: any push or force-push, rebasing a pushed line, integrating a branch,
  deleting a branch, `git worktree remove`, `--force` of any kind, anything sent upstream.
- Branch names and commits in the docs are snapshots: check `git worktree list` and
  `git status --short --branch` first. Pin reviews and tests to full SHAs.
- Never use bare `git stash`: the stash is shared by all worktrees.
- One writing agent per worktree, as assigned in `tasks/`. Never repoint a review or test
  checkout another task is using; create a fresh one.
- Keep build output inside its worktree; never share build directories between agents.

## Overview

```bash
git -C {{MAIN_CHECKOUT}} worktree list
git -C {{MAIN_CHECKOUT}} worktree list --porcelain | awk '/^worktree/{print $2}' | while read -r w; do
  echo "$w $(git -C "$w" rev-parse --abbrev-ref HEAD) dirty=$(git -C "$w" status --porcelain | wc -l)"; done
```

## New isolated issue

1. Pick the base explicitly (the line the issue belongs to) and record its full SHA in the task.
2. `git -C {{MAIN_CHECKOUT}} worktree add ../{{PROJECT}}-<issue> -b {{BRANCH_PREFIX}}<issue> <base>`
3. For personal config, run `"{{WORKCRAFT}}/core/scripts/link-config.sh" "{{OVERLAY}}/config" <worktree>`.
   For Claude Code role skills, run `"{{WORKCRAFT}}/core/scripts/role-skills.sh" <worktree> dev`.
   For Codex, append `codex "{{KNOWLEDGE}}"` to link the role and project skills.

## Review or test checkout at a pinned commit

- Review: `git -C {{MAIN_CHECKOUT}} worktree add --detach ../{{PROJECT}}-Review-<topic> <head-sha>`
  (or reuse `{{PROJECT}}-Review/` with `checkout --detach <head-sha>` when nobody uses it).
  The range is `git merge-base <review-target> <head-sha>..<head-sha>`.
- Test: `git -C {{PROJECT}}-Test checkout --detach <sha>` when free; prepare submodules and build
  artifacts there per the repo's build guide; record the full SHA and how the artifact was built.

## Sync the fork with upstream

Skip this when the project has no upstream.

1. `git -C {{MAIN_CHECKOUT}} fetch upstream`
2. Follow the fork's own sync guide or script. Rebasing `{{MAIN_BRANCH}}` rewrites a pushed line:
   ask first, then `git push --force-with-lease` only when told.
3. Issue branches based on the old line are rebased onto the new one only with the owner's OK.

## Integrate a finished issue

Only after review and the required tests passed, and the owner said so:
1. Name source and target explicitly; keep the project's commit conventions; no automatic squash.
2. Merge or rebase as the owner chooses; run the affected tests on the result.
3. Then remove the issue worktree (below). Keep its task records.

## Optional: contribute upstream

Skip this when the project has no upstream.

The owner decides. Then: a clean branch from `upstream/<default>`, only the commits that belong
upstream (no personal setup), the upstream project's conventions, owner review before pushing to
the fork and opening the upstream PR. A conflict with upstream goes back through owner review.

## Remove a worktree

1. Release the task's ownership; check uncommitted and untracked files; check the commits reached
   the intended target; keep any test evidence needed.
2. Ask, then `git -C {{MAIN_CHECKOUT}} worktree remove <path>` — never `--force` over unfinished work.

## Move or rename a worktree

1. Nothing may run inside it, no agent or editor session open there.
2. `git -C {{MAIN_CHECKOUT}} worktree move <old> <new>`, then
   `git -C {{MAIN_CHECKOUT}} worktree repair <every moved path>`; `git worktree list` shows no `prunable`.
3. Update agent data keyed by the old path.
