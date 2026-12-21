# workcraft

**en-US** · [fs-TW](docs/README.fs-TW.md)

How I set up and run a software project with AI coding agents: the roles, the workspace layout,
the knowledge system, and the working rules agents follow. Any project can start from it, and
every project I start follows it.

**Knowledge-System** is the standalone companion kit for project decisions, handoffs, and notes.
Workcraft's project setup uses the templates and skills bundled here.
[Knowledge-System on GitHub](https://github.com/yapinxxx/Knowledge-System).

## Why this repo exists

1. This repo is my own workflow methodology, built from every project I have worked on.
2. Its value is my experience: the reasons behind each rule. Others can read it, but they cannot
   copy that experience.
3. It keeps improving: when I feel it lacks something, and through every project that uses it.
4. I keep adding tools and technology to make it more reliable, because I care about software
   engineering.
5. I learn from other people's workflows and compare them with mine, but I keep my own. Everyone's
   different thinking is what makes their workflow theirs.

## How I use it

1. **Start:** take a workflow from this repo for a new project.
2. **Work:** use it, and note where it falls short.
3. **Sort each finding:** *general* (it would help similar projects) or *custom* (this project only).
4. **Apply:** general → improve this repo; custom → change only that project's copy.
5. **End:** when the project is deprecated or solid, record what the workflow taught me here.
6. **Next:** a similar project starts from the improved workflow.

The repo holds several workflows for different kinds of projects; a project picks one at
*Start* and improves it at *End*. I can also improve the repo directly at any time, outside
this loop.

| Layer | Folder | Who it is for | Contains |
|---|---|---|---|
| **Core** | [`core/`](core/README.md) | Anyone, any project | What every workflow shares: the working agreement, knowledge system, improve loop, scripts. No names, no project details |
| **Workflows** | [`workflows/`](workflows/README.md) | One kind of project each | Roles, workspace docs and worktree skill: `team-forge-pr`, `solo-fork` |
| **Profile** | [`profile/`](profile/PROFILE.md) | Me, in every project | My language, commit and report preferences; personal skills (`explain-fs-tw`) |
| **Projects** | [`projects/`](projects/README.md) | One project each | Only the values that differ (`project.env`) and extra notes. Projects with private material keep their overlay in their own private repo |
| **Tools** | [`tools/`](tools/) | This repo | Leak check (pre-commit), script tests, skill evals; see [`tools/README.md`](tools/README.md) |

How to set it up and use it, step by step: [docs/GUIDE.md](docs/GUIDE.md)
([fs-TW](docs/GUIDE.fs-TW.md)).

Versions and what changed: [CHANGELOG.md](CHANGELOG.md).

How the parts fit together and why: [ARCHITECTURE.md](ARCHITECTURE.md).

## Start a new project

```bash
cp projects/example/project.env projects/<name>/project.env   # or keep it in a private repo
$EDITOR projects/<name>/project.env                           # fill in the values
core/scripts/new-project.sh projects/<name>/project.env
```

The script creates, without overwriting anything that exists:

- **the workspace** (`$WORKSPACE`): `README.md`, `ROLES.md`, `CLAUDE.md`, `AGENTS.md`, `HANDOFF.template.md`,
  `WORKFLOW-NOTES.md` (findings about the workflow, the input of the improve loop).
  `CLAUDE.md` and `AGENTS.md` point their respective agents to the shared agreement and profile.
- **the knowledge repo** (`$KNOWLEDGE`, a new git repo): `README.md`, `GOVERNANCE.md`,
  `AGENTS.md`, `WORK.md`, `CLEANUP.md`, `templates/`, and the skills (four from core, the worktree skill from
  the chosen workflow) with the project's values filled in.

Then it prints the remaining manual steps: clone the code into the workspace, link the skills,
and create the vault folder.

For Codex skill links and existing workspaces, see [Use Codex](docs/GUIDE.md#use-codex).

## Placeholders

Templates use `{{NAME}}`; `new-project.sh` replaces them with the values from `project.env`.
The list and meaning of every placeholder is in [core/README.md](core/README.md#placeholders).

## The improve loop in practice

- **While working:** the `<slug>-workflow-feedback` skill writes each workflow finding to the
  project's `WORKFLOW-NOTES.md`, tagged `[general]` or `[custom]`. Custom ones change only that
  workspace.
- **Weekly check and project end:** general findings are rewritten without project details and
  proposed; approved ones are edited here, noted in `CHANGELOG.md` under *Unreleased*, and
  committed after review.
- **Project end:** a retro in `retros/<YYYY-MM>-<kind-of-project>.md`.
- **Safety:** every commit here passes `tools/leak-check.sh`, which blocks the names in a private
  deny-list kept outside the repo (`~/.config/workcraft/deny-words`). After cloning, run once:
  `git config core.hooksPath tools/hooks`. The pre-push hook checks the whole history and
  refuses to push until the owner has checked the employer's policy and recorded it with
  `git config workcraft.policy-checked <date>`.

## Rules for this repo

- **Commits.** [Set up the commit template and message check](tools/README.md#commit-messages). Explain why the change matters, how it works, and what you verified.

- **Core stays generic.** No company, product, host, colleague or issue names. Examples use
  made-up values (`Acme`, `#42`). A rule learned in one project is written here in general
  terms, and its project-specific story stays in that project's knowledge repo.
- **Profile is personal, not private.** Preferences only: never credentials, hosts or
  anything from an employer.
- **Change the rule here, not in the copy.** Project files that `new-project.sh` copied may
  drift on purpose. The agreement and the profile are imported, never copied.
- Commits: Conventional Commits in en-US, `type(scope): subject`, scope = top folder
  (`core`, `profile`, `projects`, `docs`). No AI co-author trailer.
