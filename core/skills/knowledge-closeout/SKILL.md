---
name: {{SLUG}}-knowledge-closeout
description: Consolidate {{PROJECT}} knowledge after work ends, and run the weekly knowledge check. Use whenever a {{PROJECT}} PR is merged or an issue is closed, a feature is "done", the owner asks to "close out", "wrap up", "archive", "hand off" or "consolidate" an item, asks for the weekly check, or wants to know which notes are stale, duplicated or obsolete — even if the knowledge repo is not named. Updates the area note, turns follow-ups into backlog lines or issue drafts, flags stale skills and memory, archives finished items, and offers a recovery test.
---

# Close out {{PROJECT}} knowledge (after merge, and weekly)

Repo: `{{KNOWLEDGE}}/`.

An item's working trail (its vault folder) is useful while it is active and noise afterwards.
Closeout keeps what a future engineer needs — how it works now, why, what went wrong and how it
was solved, what is left — in the long-lived area note here; the owner archives the vault folder.

## Mode A — close out one item (after its PRs merged)

1. **Check readiness.** Verify the linked PRs in {{FORGE}} and check any release branch.
   Only the owner confirms completion. Wait for that decision before closing the item.
   In team-forge-pr, the Manager handles all external document steps below. Code roles
   send their findings through the Coordinator.
2. **Consolidate into `areas/<feature>.md`** (from `templates/area.md` if missing). Update only
   what changed: Map, Decisions (linking `decisions/`), Known limits, Resolved problems. Set
   `verified:` to today for what you checked.
3. **Follow-ups:** open items → `WORK.md` Backlog with source. For actionable ones, **draft** an
   issue text in the vault folder and list them; never create issues yourself.
4. **Derived caches:** list agent memory entries and skills describing this feature; say which
   are now wrong and propose the edit. Do not edit them without the owner's OK.
5. **Filing.** Link durable evidence and record the PR numbers and date. Ask the owner
   to approve a destination outside active projects before moving the issue. Review
   [CLEANUP.md](../../CLEANUP.md) as a list. Ask before deleting anything.
6. **Recovery test** (ask first: it starts a separate agent and spends quota). If yes: a fresh
   subagent with no conversation context answers the questions in
   `references/recovery-test.md` from the records only. Fix the gaps it reports. If skipped,
   write "recovery test: not run" in the Done line.
7. Save as in [Saving knowledge changes](../{{SLUG}}-knowledge-resume/SKILL.md#saving-knowledge-changes).
   Report what was consolidated, archived, proposed, and any gap left.

When the whole **project** ends (deprecated or solid), also run the final harvest and offer the
retro: `{{SLUG}}-workflow-feedback`, sections 3 and 4.

## Mode B — weekly check (all items)

1. **Survey (cheap, read-only):** `python3 -I skills/{{SLUG}}-knowledge-closeout/scripts/knowledge_check.py`
   from the repo root: missing headers, `verified` older than 90 days, expired temporary docs,
   broken links, every PR/issue reference in `WORK.md`, unreviewed commits, skill links. Check
   each listed PR/issue in {{FORGE}}. List `try/` branches older than a week.
2. **Propose the week's plan and ask.** A short table, each line with a size (small / medium /
   needs an agent): status lines to update; merged items to close out; recovery tests; Backlog
   triage; stale docs to re-verify; old `try/` branches; one efficiency experiment from the `EFF`
   lines; workflow findings to harvest (count of `[general]` lines in
   `{{OVERLAY}}/WORKFLOW-NOTES.md` that are `open` or `proposed`, see
   `{{SLUG}}-workflow-feedback`). Wait for the owner's pick.
3. Do the agreed parts only. Backlog triage stays a proposal (issue draft, keep, drop).
4. Save, then report in a short table: updated, closed out, proposed issues, stale docs, left for
   next week, decisions needed.

## Document header

```yaml
---
status: current        # current | superseded | historical | temporary
authority: <what this doc is the source of truth for, or none>
source: <code paths, PR/issue numbers the facts come from>
verified: YYYY-MM-DD   # last date the facts were checked
superseded_by:         # path, when superseded
expires:               # event, when temporary (e.g. "PR #42 merged")
---
```

## Boundaries

- Never copy knowledge content into a product repo; never write secrets. Push this repo only to
  its own remote.
- {{FORGE}} is read-only: draft issue texts, never create issues or comments.
- Ask before deleting files, branches, worktrees or containers; archiving inside this repo is free.
