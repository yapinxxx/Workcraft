# tools

What keeps this repo reliable. Nothing here is copied into projects, except the skill evals,
which travel inside each skill.

| Tool | What it checks | Cost | Run |
|---|---|---|---|
| [`leak-check.sh`](leak-check.sh) | No private name enters the repo: deny-list outside the repo (each project's identifiers added by `new-project.sh`) plus built-in patterns in `leak-patterns`, exemptions in `leak-allow` | free | pre-commit hook (`--staged`); pre-push hook (`--history`, plus the owner's `workcraft.policy-checked` mark); `--all` by hand |
| [`test/`](test/) | The scripts and templates work | free, ~20 s | `tools/test/run.sh` |
| [`fs-tw-check.sh`](fs-tw-check.sh) | An fs-TW text has no Mandarin-only words (list in `profile/skills/explain-fs-tw/references/`) | free | `tools/fs-tw-check.sh <file>` |
| [`evals/`](evals/) | The skills make an agent do the right thing | **quota** | `tools/evals/run.sh` (dry run), then `--yes` |

Run `tools/test/run.sh` before every commit that touches `core/`, `workflows/` or `tools/`, and
before tagging. Run the evals before tagging when a skill changed, and after a model change.

## Commit messages

Enable the [template](commit-template.txt) and [message check](hooks/commit-msg) from a
Workcraft checkout that contains both files. The hook directory also enables the leak
checks. Set up your private deny-list first. Git shares local settings across worktrees.

```bash
git config --local commit.template tools/commit-template.txt
git config --local core.hooksPath tools/hooks
```

The leak check reads `WORKCRAFT_DENY`, then `workcraft.denyFile`, then
`~/.config/workcraft/deny-words`. For a custom location, use the same absolute path
in `WORKCRAFT_DENY` when running `new-project.sh` so it updates that list.

Use `git commit` to open the template. Replace the subject and write a bullet under
each heading. The hook checks editor messages and messages supplied by `-m` or `-F`.

```text
feat(skills): keep project skills available when Codex roles change

**Why**
- A reviewer needs the project's knowledge skills even after switching to a different role in the same worktree.

**How**
- Link project skills from the knowledge repository so role changes can remove only links from the role skill directory.
- Keep Claude Code as the default for existing two-argument calls.

**Verification**
- On an isolated checkout, switching from review to none and back changed the skill count from 8 to 5 to 8.
- Git reported a clean checkout after each switch.
```

- Use a lowercase `type(scope): summary`. Mark a breaking change with `!` before the colon.
- Start with the concrete problem. For a defect, add **Root cause** after **Why**.
- Explain the decision in **How**. Add **Impact** after it for migration or compatibility details.
- End with **Verification**. Give the check and outcome, including skipped checks.
  If untested, give the reason and remaining check.
- Keep one bullet per source line. Reviewers check that each commit explains one decision
  and that the evidence supports it. Split independent changes before review.

Git-generated merges, reverts and autosquash messages have exceptions. This is a local
check. Git's `--no-verify` option can bypass it. To check a saved message directly,
run `tools/hooks/commit-msg <message-file>`.

## Script tests (`test/`)

`run.sh [test_name ...]` runs each `test_*.sh` with `HOME` set to a fresh temp dir, so the
example project, git's global config and every file the scripts write stay inside it. Needs
bash, git and python3; uses `shellcheck` when installed.

| Test | Covers |
|---|---|
| `test_commit_message` | Editor and command-line messages, role of optional headings, Git-generated messages and leak checks |
| `test_new_project` | Both workflows bootstrap; links; no placeholder left; rerun and existing files are left alone; dry run writes nothing; bad input refused |
| `test_role_skills` | Linking, switching and clearing a role; git status stays clean; tracked skills untouched; workspace conf wins; fallback conf |
| `test_link_config` | Linking, backup of a different copy, tracked files skipped, rerun |
| `test_leak_check` | Blocks content, file names and identities on a made-up deny-list; no false positive on a longer word; missing or empty list fails closed |
| `test_knowledge_check` | Finds stale, header-less, temporary, superseded and broken-link docs; lists forge references; skill links |
| `test_eval_fixture` | The eval fixture builds, every case has its files, each scaffold rebuilds it, the seeder refuses a real overlay |
| `test_fs_tw_check` | Flags Mandarin words outside code; every shipped `*.fs-TW.md` is clean |
| `test_lint` | Every `{{X}}` is filled by `new-project.sh` and documented; every workflow has its required files; skill front matter; scripts parse |

A new script or template rule gets a test here first: it should fail before the change.

## Skill evals (`evals/`)

Cases live with their skill: `core/skills/<skill>/evals/<case>/` (`case.yaml`, `prompt.md`,
`graders/`, `scaffold.sh`), in the `claude plugin eval` format. Graders are `regex` checks on
files the agent wrote (free) and `llm` criteria (judged by a small model).

- `build-fixture.sh` builds the example project with **relative paths**, seeded by
  `seed-fixture.sh` (workflow notes with project names to strip, an active item, a stale note, a
  broken link, a temporary draft). Skills rendered from it point into whatever folder a run
  starts in.
- `run.sh` builds it once to render the skills under test, then runs `claude plugin eval
  --scaffold` on each; every case's `scaffold.sh` rebuilds the fixture in its own empty
  workspace. `seed-fixture.sh` refuses any overlay without the `.workcraft-fixture` marker.
- Each run is a full agent session on your account plus a no-skill baseline arm. `run.sh`
  defaults to `--allow-tools Write Edit --runs 1 --max-cost-usd 5 --no-publish` per skill (without
  the Write/Edit grant the agent cannot save notes and every file check fails); without `--yes` it only prints
  the commands.
- Results (JSON and HTML report per skill) go to `./workcraft-eval-results/<time>/`
  (git-ignored; `WORKCRAFT_EVAL_OUT` overrides). The temp fixture is removed afterwards;
  `--keep` keeps it for debugging.

| Skill | Case | Checks |
|---|---|---|
| workflow-feedback | `sort-general-vs-custom` | Two open notes, sorted general / custom with reasons; workcraft untouched |
| workflow-feedback | `harvest-strips-project-names` | Proposals only for open general notes, without names, keeping the reason; waits for the owner |
| knowledge-capture | `decision-with-rejected-alternative` | Dated decision record with the rejected option and its reason; evidence marked |
| knowledge-resume | `resume-reads-work-first` | Brief from WORK.md and the area note; statuses flagged unverified; no changes |
| knowledge-closeout | `weekly-check-stale-records` | Broken link, stale note, temporary draft, harvest candidates; nothing deleted |

Projects carry these cases in their rendered skills; a project adds its own cases beside them.
