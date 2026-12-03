# Closing an item

Run when the item's PRs are merged and its issue is closed. Search by the item's key; ask the
owner before deleting anything pushed or anything that needs `sudo`.

1. **Containers and servers** started for the item: stop and remove them.
2. **Temporary worktrees** with the key (`{{PROJECT}}-Dev/<Key>`, `{{PROJECT}}-Test/<Key>`):
   restore tracked files, then `git worktree remove`.
3. **PR worktree** of a merged PR: confirm on {{FORGE}} that it is merged and its head is the
   local tip, then remove `{{PROJECT}}-PR/<Feature>` and its branch (`-D`: a squash merge is
   not an ancestor). Other PR worktrees stay.
4. **Role worktrees** back to idle: `{{PROJECT}}-Fix`, `{{PROJECT}}-Review` →
   `git switch --detach origin/{{MAIN_BRANCH}}`.
5. **Branches** with the key: local; remote only after the PR is merged. Check a squash-merged
   branch's content is on `{{MAIN_BRANCH}}` before deleting it.
6. **Backup tags** made for the item.
7. **Notes:** decisions and pitfalls → `areas/` and agent memory; open follow-ups → Backlog;
   evidence worth keeping copied from worktrees into the vault folder; WORK.md line → Done; the
   owner moves the vault folder to `4. Archives/`.
