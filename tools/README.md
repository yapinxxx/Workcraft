# tools

What keeps this repo reliable. Nothing here is copied into projects, except the skill evals,
which travel inside each skill.

| Tool | What it checks | Cost | Run |
|---|---|---|---|
| [`leak-check.sh`](leak-check.sh) | No private name enters the repo: deny-list outside the repo (each project's identifiers added by `new-project.sh`) minus exact phrases in the private allow-list (`~/.config/workcraft/allow-words`), plus built-in patterns in `leak-patterns`, exemptions in `leak-allow` | free | pre-commit hook (`--staged`); pre-push hook (`--history`, plus the owner's `workcraft.policy-checked` mark); `--all` by hand |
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

## Pull requests

Prepare the squash message locally with Git, Bash and Python 3. The
[PR template](../.github/pull_request_template.md) is a plain Markdown file.
The first line of your draft becomes the title. Leave one blank line before the body.

### Draft and check offline

Run from the Workcraft checkout. This creates a draft in the worktree's Git
metadata, outside the files you stage. Running it again opens the existing draft.

```bash
draft=$(git rev-parse --git-path WORKCRAFT_PR.md)
if [ ! -e "$draft" ]; then
    printf 'type(scope): summarize the change\n\n' > "$draft"
    cat .github/pull_request_template.md >> "$draft"
fi
printf 'Draft: %s\n' "$draft"
```

Open the printed path in your editor.
Replace the title and every comment. Describe the problem in **Why**, the design
decision in **How**, and the checks and outcomes in **Verification**. Add **Root cause**
after **Why** for a defect. Remove **Impact** if there are no migration or compatibility
details. The example under [Commit messages](#commit-messages) is a complete draft.

```bash
draft=$(git rev-parse --git-path WORKCRAFT_PR.md)
python3 -I tools/check-commit-message.py --pr-file "$draft"
tools/hooks/commit-msg "$draft"
bash tools/test/run.sh
git diff --check
git diff --cached --check
```

The PR check prints a success message or explains the first error. Recheck after
editing. Review the diff and test evidence yourself. To inspect the branch after
committing, use `git log --oneline main..HEAD` and `git diff main...HEAD`.
Run `git hook run pre-push` to check the local history and owner policy mark
without contacting a remote. The leak check needs your private deny-list.

### Publish when ready

Use the first line as the PR title and the text from line three onward as its
description. Confirm the same text in the squash dialog. [PR #1](https://github.com/yapinxxx/Workcraft/pull/1)
illustrates how to explain role switching with observed skill counts.

For an already published PR, the optional JSON input accepts
`gh pr view 1 --json title,body | python3 -I tools/check-commit-message.py --pr`.

## Script tests (`test/`)

`run.sh [test_name ...]` runs each `test_*.sh` with `HOME` set to a fresh temp dir, so the
example project, git's global config and every file the scripts write stay inside it. Needs
bash, git and python3; uses `shellcheck` when installed.

| Test | Covers |
|---|---|
| `test_pr_message` | Offline squash drafts, title and body checks, template prompts and optional JSON input |
| `test_commit_message` | Editor and command-line messages, role of optional headings, Git-generated messages and leak checks |
| `test_new_project` | Both workflows bootstrap; links; no placeholder left; rerun and existing files are left alone; dry run writes nothing; bad input refused |
| `test_role_skills` | Linking, switching and clearing a role; git status stays clean; tracked skills untouched; workspace conf wins; fallback conf |
| `test_link_config` | Linking, backup of a different copy, tracked files skipped, rerun |
| `test_leak_check` | Blocks content, file names and identities on a made-up deny-list; no false positive on a longer word; missing or empty list fails closed; the allow-list frees only the exact phrase, in content, file names and `--all` |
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

### Private deny-list location

Setup and scanning both call `tools/deny-path.sh`. Set `WORKCRAFT_DENY` in the
environment for both commands, or configure `workcraft.denyFile` in the Workcraft
checkout. The environment wins. The fallback is `~/.config/workcraft/deny-words`.
Relative paths resolve from the Workcraft root. Keep the list outside the repository.
After changing paths, reconcile any identifiers left in the previous private list.

## Local review shortcuts

Run these from the repository root. Both commands use only Python 3 and local Git.
They make no network or model requests.

```bash
python3 tools/review.py branches origin/main branch-a branch-b
python3 tools/review.py log /path/to/one-run.log
```

Replace the examples with local refs and a saved log. Each branch is compared
with its merge base against the supplied base. Uncommitted edits are excluded.
Renames count as deletion and addition. The first ten shared paths identify
where to read the diff. Shared paths alone cannot establish a conflict.
Check the printed base and tip IDs before reusing evidence.

To see just the summary while retaining all diagnostics locally, run in Bash:

```bash
set -o pipefail
log=$(mktemp) || exit 1
printf 'Private test log: %s\n' "$log"
bash tools/test/run.sh 2>&1 | tee "$log" | python3 tools/review.py log
```

Use a fresh log per run. The helper expects the standard runner format with
one header per distinct suite and a final total. Exit 0 means reported success,
1 names failed suites and 2 means the input or comparison could not be verified.
Keep pipefail enabled so an unsuccessful runner also fails the pipeline.
For failures, inspect the named suite in the private log locally. Logs may
contain sensitive paths. Remove them after review. A saved summary describes
only that run and cannot certify a newer revision.
