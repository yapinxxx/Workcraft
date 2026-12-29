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

- Script tests refuse to start outside `tools/test/run.sh`. Started directly, they used the real
  home and deleted the private deny-list. (From a solo-fork project.)
- Added Codex workspace and knowledge instructions plus project and role skill links for Codex sessions.

**Breaking** (allowed below 1.0): new layout with `workflows/`, and `project.env` needs
`WORKFLOW=` and `LEEWAY=`. Rename `OVERLAY` to `LEEWAY` before setup or role configuration.
Keep the same path. Existing workflow-feedback skills retain their original wording.
Team role setup rejects legacy settings before writing Manager files.

- **Leeway repo per project.** `new-project.sh` writes the workspace files, `WORKFLOW-NOTES.md`,
  `project.env`, `.workcraft` (adopted version) and `config/` into a private Leeway repo and
  symlinks them into the workspace; the product repo is never touched.
- **Named frameworks.** `workflows/README.md` defines the Workcraft framework (default, code
  projects) and the Vault framework (notes vaults, in trial). A project records it as `FRAMEWORK=`
  in `workcraft.env`; without the line it uses the default, so existing projects need no change.
- **Several workflows.** `core/` keeps what every workflow shares; `workflows/team-forge-pr/`
  (team repo, reviewed PRs) and `workflows/solo-fork/` (one person on a fork) hold roles,
  workspace docs, the worktree skill and the role → skill mapping.
- **Safe harvest.** Before a rule from a project enters workcraft: a crossing check (allow-list
  of what may cross, review by a reader with no project context), owner approval, a 7-day
  cooling-off and a second check. `new-project.sh` adds each project's identifiers to the
  private deny-list; `leak-check.sh` adds built-in patterns (private IPs, internal hosts,
  e-mail addresses, home paths) and a `--history` mode; a pre-push hook needs a clean history
  and the owner's `workcraft.policy-checked` mark.
- **Allow-list for deny hits.** `leak-check.sh` reads a private `~/.config/workcraft/allow-words`
  (`$WORKCRAFT_ALLOW`): each allowed phrase is masked before the deny-list is checked, so a
  public name (workcraft itself, a forge account) can pass while the deny-list stays strict.
  `new-project.sh` points to it after adding names.
- **Tools.** Script tests (`tools/test/run.sh`, each in a temp HOME) and a template/skill lint;
  skill evals in `claude plugin eval` format against a seeded example fixture
  (`tools/evals/run.sh`, dry run unless `--yes`, cleans up after itself); `fs-tw-check.sh`.
- **Docs and profile.** `docs/GUIDE.md` and `docs/GUIDE.fs-TW.md` (setup, starting a project,
  daily work, the improve loop, updating); an architecture diagram in the guides and as
  standalone illustrated SVGs in en-US and fs-TW; the `explain-fs-tw` profile skill with a
  Mandarin → Taigi word list.
- **en-US original for translations.** The profile requires an en-US original beside every
  zh-TW or fs-TW file, written first as the source for the translation.

- **Rules load by themselves again.** The generated workspace `CLAUDE.md` imports the README,
  roles, agreement and profile. A `CLAUDE.md` generated since the shared client templates only
  asks for them to be read: add the lines of `core/agents/claude.imports.md` by hand, with
  `{{WORKCRAFT}}` replaced by the path of your checkout.
- **Script paths follow the checkout.** Rendered roles, README and worktree skills name the real
  Workcraft folder instead of `~/github-project/workcraft`. For an existing team project,
  run setup with `--dry-run`. If flagged, open the named worktree skill and replace only
  the old link-config.sh executable with the quoted path shown. Preserve the arguments
  and local edits. Repeat the dry run and use `--check-paths` if available. Review older
  README and ROLES commands against the templates separately. Setup never rewrites them.
- **solo-fork without an upstream.** The templates say which parts to skip.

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
