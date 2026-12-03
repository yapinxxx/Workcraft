# projects

One folder per project that starts from workcraft, holding only what differs from core:

| File | What |
|---|---|
| `project.env` | The placeholder values for `core/scripts/new-project.sh` |
| `NOTES.md` (optional) | Why this project deviates from core, if it does |

Only my own, public-safe projects live here. A project with private material (an employer's
code, internal hosts, colleagues) keeps its `project.env` and its filled-in files in its own
private repo, and only *uses* this repo: its workspace `CLAUDE.md` imports
`core/agreement/AGREEMENT.md` and `profile/PROFILE.md` from here. Nothing flows back except a
rule rewritten in general terms.

[`example/`](example/project.env) shows every value with made-up data.

## Updating a project after core changes

The agreement and profile are imported, so they update by themselves. Copied files (roles,
workspace docs, knowledge skeleton, skills) belong to the project; compare and port by hand:

```bash
core/scripts/new-project.sh projects/<name>/project.env --dry-run              # files core would add
git log --oneline <adopted-commit>..HEAD -- core/                               # what changed in core since
diff -u workflows/<workflow>/skills/worktree/SKILL.md <knowledge>/skills/<slug>-worktree/SKILL.md   # placeholders vs values
```

Record the workcraft commit a project was created from in its knowledge repo's first
commit message, so `<adopted-commit>` is known.
