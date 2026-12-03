---
name: {{SLUG}}-knowledge-resume
description: Recover the context of earlier {{PROJECT}} work before continuing it, so nothing is investigated twice. Use whenever the owner starts new development from {{MAIN_BRANCH}}, resumes or reopens a feature or issue, asks "what was I doing on X", "where are we with X", "what did we decide about X", or before branching a new Dev/Fix worktree in the {{PROJECT}} workspace — even if the knowledge repo is not mentioned. Reads the knowledge repo (WORK.md, areas/, decisions/) and the item's vault main note, checks the recorded status against {{FORGE}} and git, and gives a short verified context brief.
---

# Resume {{PROJECT}} work from the knowledge repo

Knowledge repo: `{{KNOWLEDGE}}/`. Its job: when the owner comes back to related work weeks or
months later, recover the context quickly and continue without repeating earlier
investigations. This skill is the "read" side.

## Why the checks matter

Records drift: a note can say a PR is "not opened" while the forge shows it merged. A brief
built on stale records sends the next session down the wrong path, so status always comes from
{{FORGE}} and git, never from the notes alone. Notes own the *why*; the forge owns the *state*.

## Steps

1. **Find the item.** Read `WORK.md`. Match the request to a key (`<Issue>-<Topic>`) or a
   feature area (`areas/<feature>.md`). Nothing matches → new work, go to step 6.
2. **Read in this order** (stop when you have enough):
   1. `areas/<feature>.md` — the feature as it is now.
   2. The item's vault folder `{{VAULT}}/1. Projects/<Feature>/` (paused: `1. Projects/_Paused/`;
      ongoing duties: `2. Areas of responsibility/`; finished: `4. Archives/`) — its main note
      `<Feature>.md`: goal, state, todos, decisions, pitfalls, progress log.
   3. `decisions/` entries linked from them.
   4. Only then code: the module `README.md` / `CLAUDE.md`, then the files in the area map.
3. **Verify the state** (read-only):
   - Look up every PR or issue number in {{FORGE}}; note merged / open / closed and dates.
   - For branches named in the records, fetch only what you need, with a time limit, in the
     reference checkout `{{WORKSPACE}}/{{MAIN_CHECKOUT}}`:
     `timeout 60 git -C <checkout> fetch -q origin {{MAIN_BRANCH}} <branch>`. If it fails, do not
     retry: use existing `origin/*` refs and say which may be old.
   - If a fix was meant for both `{{MAIN_BRANCH}}` and a release branch, check both.
4. **Freshness check** for the files you read:
   `python3 -I skills/{{SLUG}}-knowledge-closeout/scripts/knowledge_check.py --path <files>`
   (from the repo root). If it says `skill links: BROKEN`, tell the owner at once.
5. **Give the brief**, marking each line **[verified]** (seen today) or **[from notes]**:

   ```
   ## <key or feature> — context brief (<date>)
   Purpose: …
   Current state: … (PRs/branches with their real status)
   How it works: … (components, where data lives, key functions)
   Decisions: … (with links)
   Constraints / known limits: …
   Pitfalls to avoid: …
   Next step: …
   Records out of date: … (what was stale, and the correct value)
   Knowledge to review: N commits since `reviewed` (always on the first workday of the week)
   ```

   Keep it short; link to the records rather than copying them.
6. **New work:** the item gets a vault folder `1. Projects/<Feature>/` with its main note
   `<Feature>.md`, and whoever coordinates in this workflow (a Manager folder
   `{{PROJECT}}-Manager/<Feature>/` in team-forge-pr; the owner's `tasks/` records in solo-fork);
   add a line to `WORK.md` Active.
   Read the related `areas/` note first.
7. **Fix stale status** you found, then save as below. Tell the owner what changed.

## Saving knowledge changes

Do not ask before changing this repo; the owner reviews the week's commits instead. So every
change lands in a commit the owner can review:

0. `git pull --rebase --autostash` before changing files (if a remote exists).
1. Stage only your own files (`git add <path>`, never `-A` / `.`); check `git status -s`.
2. Commit as Conventional Commits in {{COMMIT_LANG}}: `type(scope): subject`, short bullets in
   the body. Types `docs`, `feat`, `fix`, `chore`; scopes `work`, `areas`, `decisions`,
   `skills`, `templates`, `proposal`, or the item key. No personal names, no AI co-author trailer.
3. Right after each commit: `git pull --rebase --autostash && git push` (standing approval for
   this repo only). Rejected → pull and push once more, then stop and tell the owner. Never
   force-push.
4. When the owner says the commits are reviewed: `git tag -f reviewed <commit>` (local).

## Boundaries

- Product repos and {{FORGE}} are read-only here: never push a product repo, never create
  issues or comments.
- Never copy knowledge content into a product repo; never write secrets.
- If a record and the code disagree, trust the code and say so in "Records out of date".
