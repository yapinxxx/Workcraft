---
name: {{SLUG}}-workflow-feedback
description: Record and route findings about the {{PROJECT}} workflow itself — roles, review gates, skills, scripts, working rules — and harvest the general ones into workcraft. Use whenever the owner says the workflow "lacks", "should", "next time we should", "this step is missing", "that rule was wrong", corrects how a role or gate worked, or a handoff went wrong because of the process; also during the weekly knowledge check and at the project's end (harvest). Sorts each finding as general or custom, applies custom ones to this workspace only, and turns general ones into project-free proposals the owner approves.
---

# {{PROJECT}} workflow feedback

The workflow this project uses came from workcraft (`{{WORKCRAFT}}`). Projects improve it:
findings are noted while working, custom ones change only this project, general ones flow back
to workcraft. Notes file: `{{OVERLAY}}/WORKFLOW-NOTES.md` (linked into the workspace). The
overlay `{{OVERLAY}}` is this project's private repo for its workflow files; commit notes and
custom changes there after the owner's review.

## 1. Note the finding (when it happens)

Trigger: the owner corrects the process ("you should have asked before…", "next time…", "this
step is missing"), or a handoff failed because of the workflow, not the code.

1. Write one line under `## Notes`, status `open`:
   `- <date> [general|custom] <what happened> → <the change>. Status: open`
2. **Sort it** and say why in one sentence; the owner confirms or flips it.
   - *General:* the problem would recur in another project of the same kind (a review gate, a
     reporting rule, a git step).
   - *Custom:* it depends on this project's tools, people, release process or naming.
   - Unsure → ask; do not guess silently.
3. Say in one line what was noted. A product bug or code knowledge is not a workflow finding:
   route it to the knowledge repo instead (`{{SLUG}}-knowledge-capture`).

## 2. Apply a custom finding

Propose the exact edit to this project's copy (`ROLES.md`, the active client entry file in `{{OVERLAY}}`, or a
skill under `{{KNOWLEDGE}}/skills/`), wait for the owner's yes, apply it, then set the line to
`Status: applied (<file>)`. Workcraft and the product repo are not touched.

## 3. Harvest general findings (weekly check, project end, or on request)

1. List the `[general]` lines whose status is `open` or `proposed`, and the `approved` ones whose
   cooling-off is over (step 5).
2. For each, write the **rewritten rule** for workcraft:
   - No project, product, company, host, colleague or issue names; no paths of this project.
     Keep the *reason* — it is the valuable part — told as the kind of situation
     ("a PR branch was force-pushed after a conflict before the owner saw the resolution").
   - Say where it goes: `core/agreement/AGREEMENT.md`, a shared skill in `core/skills/`, or a
     file of the workflow this project uses (`workflows/<workflow>/ROLES.template.md`, its skills)
     — or a new workflow, if this kind of project fits none of the existing ones.
   - If an existing rule already covers it, propose sharpening that rule instead of adding one.
3. **Crossing check** before showing anything ([references/crossing-check.md](references/crossing-check.md)):
   - Part 1, allow-list: only rules about how people and agents work may cross. Product
     behaviour, architecture, customers, security findings, numbers or plans never do; a
     finding that needs them stays `[custom]`.
   - Part 2, a fresh reviewer that sees **only the proposed text** (a subagent with no project
     context, or the owner with the checklist) judges whether a stranger could identify the
     employer or learn something confidential. Rework until it passes.
4. Show all proposals in one list with their crossing-check verdict; set each line to
   `Status: proposed (crossing check: pass)`. Wait for the owner to pick (yes / change / drop).
   A yes sets `Status: approved (<date>)`; the approved text stays in the notes line, in the
   overlay. Nothing is written to workcraft yet.
5. **Cooling-off:** an approved rule waits at least 7 days, until a later weekly check. Then
   it gets a second crossing check (a fresh reviewer again) and the owner reads it once more;
   only if both still pass does it go on. A detail that felt normal right after the problem is
   easier to spot a week later. Exception: the owner confirms the project holds no employer or
   third-party material (a personal project); then step 6 may follow right away.
6. For each rule that passed, in `{{WORKCRAFT}}`:
   - edit the file; add a line under `## Unreleased` in `CHANGELOG.md`;
   - run `tools/leak-check.sh` (the pre-commit hook runs it too); fix anything it finds;
   - leave it uncommitted for the owner's review (the owner may batch several), then commit
     `type(scope): subject` in en-US when told.
7. Set the notes line to `Status: harvested (<commit subject or version>)`, or
   `Status: dropped (<reason>)`.

## 4. At the project's end

When the project is deprecated or solid, after the last harvest, offer a retro for workcraft:
`retros/<YYYY-MM>-<kind-of-project>.md` — what kind of project it was, which workflow and
version it used, what worked, what did not, what changed and why. Named by kind
("team product with reviewed PRs"), never by the project's real name. Leak check before commit.

## Boundaries

- Never commit to workcraft without the owner's review; never push it.
- Never copy project material into workcraft: only rewritten, project-free rules that passed
  the crossing check. When in doubt, it stays custom.
- The owner decides general vs custom when unsure, and every harvest.
