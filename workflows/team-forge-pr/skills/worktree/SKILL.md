---
name: {{SLUG}}-worktree
description: Manage the {{PROJECT}} worktrees under {{WORKSPACE}} - add a feature worktree ({{PROJECT}}-Dev/<Feature>) or test worktree ({{PROJECT}}-Test/<Issue>-<Topic>), prepare a PR in its own worktree {{PROJECT}}-PR/<Feature> (after the owner's code review), handle a conflict with the base, remove a PR worktree once merged, and remove, move or rename a worktree. Use when the user asks to create, list, sync, rebase, clean up, move or rename a {{PROJECT}} worktree or branch slot.
---

# {{PROJECT}} worktree management

Paths are relative to `{{WORKSPACE}}`. Run git commands from `{{MAIN_CHECKOUT}}/` (owns `.git`).
Layout, roles and naming: the workspace `README.md` and `ROLES.md`.

## Ground rules

- **Ask first** before: any push or force-push, rebasing or resetting a branch that exists on
  `origin`, deleting a branch, `git worktree remove`, `--force` of any kind.
- Never rename a pushed branch. Folders may be renamed; branches keep their names.
- Never use bare `git stash` / `stash pop`: the stash is shared by all worktrees. Prefer a WIP
  commit; if stashing, `git stash push -u -m "<unique-tag>"` and apply by SHA.
- Before any destructive step, snapshot: `git -C <wt> rev-parse HEAD`, `git -C <wt> status --porcelain`.
- Folder names are Like-This.

## Overview

```bash
git -C {{MAIN_CHECKOUT}} worktree list
git -C {{MAIN_CHECKOUT}} worktree list --porcelain | awk '/^worktree/{print $2}' | while read -r w; do
  echo "$w $(git -C "$w" rev-parse --abbrev-ref HEAD) dirty=$(git -C "$w" status --porcelain | wc -l)"; done
```

## Add a worktree

1. `git -C {{MAIN_CHECKOUT}} fetch origin`
2. Feature: `git -C {{MAIN_CHECKOUT}} worktree add ../{{PROJECT}}-Dev/<Feature> -b {{BRANCH_PREFIX}}Dev_<Feature> origin/{{MAIN_BRANCH}}`
   Test: `git -C {{MAIN_CHECKOUT}} worktree add ../{{PROJECT}}-Test/<Issue>-<Topic> -b <branch> origin/{{MAIN_BRANCH}}`
   Existing branch: drop `-b`, pass the branch name.
3. Rename the admin dir to the folder path with `/` → `-` (below).
4. Personal config, if the project has some: `~/github-project/workcraft/core/scripts/link-config.sh <config-dir> <worktree>`.
5. For Claude Code role skills, run `"{{WORKCRAFT}}/core/scripts/role-skills.sh" <worktree> <role>`.
   For Codex, append `codex "{{KNOWLEDGE}}"` to link the role and project skills.

## Prepare a PR ({{PROJECT}}-PR/<Feature>)

`{{PROJECT}}-PR/` is a plain folder that stays; each PR gets its own worktree.

0. **Gate:** the owner has code-reviewed the merged dev branch in `{{PROJECT}}-Dev/<Feature>/`
   (tell them to open that worktree; it has the debug setup) and said OK. Ask before creating
   the PR worktree. Not reviewed yet → remind them and stop.
1. `git -C {{MAIN_CHECKOUT}} fetch origin`
2. `git -C {{MAIN_CHECKOUT}} worktree add ../{{PROJECT}}-PR/<Feature> -b {{BRANCH_PREFIX}}PR_<Feature> origin/{{MAIN_BRANCH}}`,
   then "Add a worktree" from step 3 (role `pr`).
3. Bring over only the feature commits, without personal setup commits:
   `git -C {{PROJECT}}-PR/<Feature> cherry-pick <base>..{{BRANCH_PREFIX}}Dev_<Feature>`, then fold fix
   commits into the commit they fix (`cherry-pick -n` + `commit --amend --no-edit` when
   interactive rebase is unavailable). Keep the owner's chosen commits as they are.
4. Check `git diff {{BRANCH_PREFIX}}Dev_<Feature> HEAD` is empty (or only the dropped setup); show
   `git log origin/{{MAIN_BRANCH}}..` and `git diff origin/{{MAIN_BRANCH}} --stat`; wait for review.
5. Push only when told: `git -C {{PROJECT}}-PR/<Feature> push -u origin {{BRANCH_PREFIX}}PR_<Feature>`.
6. **Conflict with the base** (now, at a release cherry-pick, or after the PR is open):
   fix → owner reviews again → PR. Report the file, function and the merged change that caused
   it, and whether that change overlaps this feature. Text-only: resolve locally, verify each
   commit, show `git range-diff <old-base>..<old-tip> <new-base>..HEAD`, and wait for the owner's
   review before any (force-)push. Design conflict: give options with a recommendation; the
   owner decides.

### After the PR is merged

1. Confirm on {{FORGE}} that it is merged and its head is the local tip.
2. Check the worktree is clean, then ask. Remove only that PR's worktree and branch:
   `git -C {{MAIN_CHECKOUT}} worktree remove ../{{PROJECT}}-PR/<Feature>` and
   `git -C {{MAIN_CHECKOUT}} branch -D {{BRANCH_PREFIX}}PR_<Feature>` (`-D`: a squash merge isn't an
   ancestor); the remote branch too if the forge kept it (ask).

## Remove a worktree

1. Check uncommitted files, and that the branch is pushed (`@{u}` 0 ahead) or merged. Report and ask.
2. Save anything uncommitted as a patch if the owner wants it kept.
3. `git -C {{MAIN_CHECKOUT}} worktree remove <path>` (`--force` only after the owner agreed to drop changes).
   The branch is kept; deleting it is a separate, explicit request.

## Move or rename a worktree

1. Nothing may run inside it (`readlink /proc/*/cwd`), no agent or editor session open there.
2. `git -C {{MAIN_CHECKOUT}} worktree move <old> <new>`.
3. Rename the admin dir (below), then `git -C {{MAIN_CHECKOUT}} worktree repair <every moved path>`;
   `git worktree list` shows no `prunable`.
4. Verify HEAD and `status --porcelain` match the snapshot. Open a new session at the
   new path and confirm the project's instructions and skills are available.

### Rename the admin dir

```bash
NG={{MAIN_CHECKOUT}}/.git; old=<current admin name>; new=<path with / -> ->
mv "$NG/worktrees/$old" "$NG/worktrees/$new"
echo "gitdir: $PWD/$NG/worktrees/$new" > <worktree>/.git
git -C {{MAIN_CHECKOUT}} worktree repair <worktree>
```
