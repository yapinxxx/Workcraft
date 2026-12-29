# workcraft guide

How to set up workcraft, start a project from it, work with it every day, and feed what you
learn back into it. fs-TW version: [GUIDE.fs-TW.md](GUIDE.fs-TW.md). Why the parts are shaped
this way: [../ARCHITECTURE.md](../ARCHITECTURE.md).

## 1. What workcraft is

A personal repo of **workflows for working with AI coding agents**: who does what (roles), where
each role works (workspace and worktrees), how knowledge is kept (knowledge repo and vault), and
the rules agents follow. A project does not copy a framework; it takes one workflow, fills in its
own values, and keeps improving both itself and workcraft.

How a project is built from workcraft, and how what it learns flows back:

```mermaid
flowchart LR
    subgraph WC["workcraft repo"]
        core["core/<br/>agreement · knowledge system · improve loop · scripts"]
        wf["workflows/<br/>team-forge-pr · solo-fork"]
        prof["profile/<br/>my preferences · personal skills"]
        tools["tools/<br/>leak check · tests · evals"]
    end
    subgraph P["one project"]
        env["project.env<br/>(private)"]
        ov["Leeway repo (private)<br/>ROLES · CLAUDE · WORKFLOW-NOTES"]
        kn["knowledge repo<br/>WORK.md · areas · decisions · skills"]
        ws["workspace folder<br/>symlinks + code checkouts"]
        prod["product repo<br/>(never touched)"]
    end
    np[["new-project.sh"]]
    env --> np
    core --> np
    wf --> np
    np -- "templates filled once" --> ov
    np -- "templates filled once" --> kn
    ov -. symlinks .-> ws
    prod --- ws
    core -. "imported every session" .-> ws
    prof -. "imported every session" .-> ws
    ov -- "[general] findings" --> harvest(["harvest:<br/>rewrite without names, owner approves"])
    harvest -- "approved rule" --> core
    harvest -- "approved rule" --> wf
    tools -. "checks every commit" .-> WC
```

Just the picture, with icons and notes: [architecture.svg](architecture.svg).

| Term | Meaning |
|---|---|
| **Workflow** | A way of running one kind of project: `team-forge-pr` (team repo, reviewed PRs) or `solo-fork` (one person on a fork) |
| **Template** | A file with `{{PLACEHOLDERS}}`, copied into a project and filled in once |
| **Imported** | A file the project reads from workcraft every time (the agreement, the profile), never copied |
| **Leeway** | The project's private git repo for its workflow files, symlinked into the workspace |
| **Knowledge repo** | The project's notes: work index, area notes, decisions, and its skills |
| **Finding** | Something the workflow got wrong or lacked, tagged `[general]` or `[custom]` |

## 2. One-time setup

```bash
git clone <your copy> ~/github-project/workcraft && cd ~/github-project/workcraft
git config user.name "<personal name>"; git config user.email "<personal email>"   # never a work identity
git config core.hooksPath tools/hooks                  # leak check before every commit
mkdir -p ~/.config/workcraft && $EDITOR ~/.config/workcraft/deny-words && chmod 600 ~/.config/workcraft/deny-words
tools/test/run.sh                                      # all tests should pass
```

The deny-list holds one regex per line: employer, product, host and colleague names. It stays
outside the repo because the list itself is private. Without it every commit is refused.
`new-project.sh` adds each new project's names to it.

Deny first, then allow what you know is public. `~/.config/workcraft/allow-words` (also
private, optional) holds phrases that may pass the deny-list, for example this repo's own name or
your forge account. Put one literal phrase per line. Matching ignores case and treats punctuation literally. The entry `acme/tools` lets that slug through but
still blocks a lone `acme`.

The same hooks folder holds a pre-push hook: it checks the whole history and refuses to push
until you have checked your employer's policy on personal repos and recorded it yourself with
`git config workcraft.policy-checked <YYYY-MM-DD>`. Push only to a personal private remote,
never to your employer's servers.

Personal skills (optional, once per machine): `ln -s ~/github-project/workcraft/profile/skills/* ~/.claude/skills/`.

## 3. Start a project

1. **Pick a workflow** ([`workflows/README.md`](../workflows/README.md)): a team repo with
   reviewed PRs → `team-forge-pr`; your own fork of someone else's project → `solo-fork`.
2. **Write its values:** copy [`projects/example/project.env`](../projects/example/project.env)
   to a private place (a project with employer material never puts it in this repo) and fill
   in name, slug, paths, main branch, forge, vault, commit language.
3. **Preview, then run:**
   ```bash
   core/scripts/new-project.sh <path>/project.env --dry-run
   core/scripts/new-project.sh <path>/project.env
   ```
   It writes Leeway and the knowledge repo, links Leeway files into the workspace,
   and never overwrites a file that exists (it says `exists` and leaves it).
4. **Do the printed manual steps:** clone the code into the workspace, link the project
   skills, create the first vault folder, put personal config (`.envrc`, `.vscode`) into
   `Leeway/config/`. Open Claude Code once in the workspace and approve the external files;
   until then the shared rules are not loaded.
5. **Review and commit** Leeway and the knowledge repo: `docs: start from workcraft <version>`.

The product repo is never touched. Its git history stays clean of personal files.

### Use Codex

Run `new-project.sh` with the existing `project.env` to add the Codex entry points to an
existing project. Preview it with `--dry-run` first. If you already have a workspace
`AGENTS.md`, merge in the generated guidance by hand.

From your Workcraft checkout, with the paths from `project.env`:

```bash
core/scripts/role-skills.sh "$WORKSPACE" none codex "$KNOWLEDGE"
core/scripts/role-skills.sh "$WORKTREE" "$ROLE" codex "$KNOWLEDGE"
```

The first command installs the project skills for a session opened at the workspace root.
The second installs the project and role skills for a session opened in the selected
worktree. Set `WORKTREE` to its path and `ROLE` to a role from the workspace's
`role-skills.conf`. Set `ROLE_SKILLS_SRC` if you keep shared role skills somewhere other
than `~/github-project/agent-skills`. Links in a Git worktree
are excluded locally. Use `$<slug>-knowledge-resume` to confirm the session can see the skill.

When you open Codex directly in a product worktree, tell it to read the workspace
`AGENTS.md` using its full path and give it the assigned role and handoff. Codex discovers
project instructions within the product checkout, so this adds the Workcraft context alongside
the product's own instructions.

## 4. Daily work

| When | What you do | Who helps |
|---|---|---|
| Starting or resuming an item | Ask to resume it; the agent reads WORK.md, area notes and the forge first | `<slug>-knowledge-resume` |
| A decision, a root cause, a trap | Say "remember this"; it goes to the vault note or the knowledge repo | `<slug>-knowledge-capture` |
| New worktree for a role | Ask for it; one folder per role and feature | `<slug>-worktree`, `role-skills.sh`, `link-config.sh` |
| The process went wrong | Say what should have happened; it becomes a finding | `<slug>-workflow-feedback` |
| Item done / Friday | Ask for the close-out or the weekly check | `<slug>-knowledge-closeout` |

The rules agents follow come from `core/agreement/AGREEMENT.md` and `profile/PROFILE.md`,
imported by the workspace `CLAUDE.md`, so a change here reaches every project at once.

## 5. The improve loop

1. **Note:** each finding is one line in Leeway's `WORKFLOW-NOTES.md`, tagged
   `[general]` (would recur in similar projects) or `[custom]` (this project only), status `open`.
2. **Custom:** the agent proposes the edit to the project's own copy; you approve; status `applied`.
3. **General (weekly or at the end):** the agent rewrites it without project names, keeps the
   reason, says which workcraft file it belongs in, and a reviewer with no project context
   checks it (the crossing check); status `proposed`. You pick yes / change / drop.
4. **Cooling-off:** a yes sets `approved`; the rule waits at least 7 days in the private
   Leeway, then gets a second crossing check and a second read from you.
5. **Into workcraft:** rules that still pass are edited here, noted under *Unreleased* in
   `CHANGELOG.md`, leak-checked, reviewed and committed; status `harvested`.
6. **Project end:** a retro in `retros/<YYYY-MM>-<kind-of-project>.md`, named by the kind of
   project, never its real name.

## 6. Versions and updating a project

- workcraft is tagged when a tested batch is finished or before a project adopts or updates
  ([`CHANGELOG.md`](../CHANGELOG.md)). Below 1.0 a breaking change bumps MINOR.
- Each Leeway repo records the version it started from in `.workcraft`.
- **Updating** (no script yet, on purpose): read the CHANGELOG between the two versions, then
  `git diff <old>..<new> -- core workflows/<workflow>` and carry the changes you want into the
  Leeway and the knowledge repo's skills by hand. Imported files (agreement, profile) update
  by themselves.

### Upgrade from OVERLAY

In each active `project.env`, rename `OVERLAY` to `LEEWAY` and update references to that variable.
Keep the folder and links in place. Remove any old `OVERLAY` export from the setup shell.
Team role setup stops if the old setting is still present.

Run `bash core/scripts/new-project.sh <path>/project.env --check-paths` before setup.
The old workflow-feedback label is accepted. If a path is flagged, check the generated
field against the configured location and preserve local edits.

## 7. Tools

| Tool | Use |
|---|---|
| `tools/leak-check.sh` | Runs before every commit; `--all` checks the whole repo; `--history` every commit (the pre-push hook) |
| `tools/test/run.sh` | Script and template tests, free; run before committing `core/`, `workflows/`, `tools/` |
| `tools/evals/run.sh` | Skill evals; dry run by default, `--yes` spends quota |
| `tools/fs-tw-check.sh` | Flags Mandarin-only words in an fs-TW text |

Details: [`tools/README.md`](../tools/README.md).

## 8. Common questions

- **Can I edit a project's ROLES.md directly?** Yes, through the workspace link; it lands in the
  Leeway. If the change would help other projects too, note it as `[general]`.
- **A script says `exists`.** It never overwrites. Move or merge the file by hand, then rerun.
- **The commit is blocked by the leak check.** Rewrite the line in general terms; do not weaken
  the deny-list.
- **Which workflow if none fits?** Start from the closest one; at the end, the retro says why
  it did not fit, and a new workflow can come from that.
