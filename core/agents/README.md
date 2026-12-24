# Client adapters

The same workflow can be used by both clients. Edit the workflow's
`RULES.template.md` once. Put cross-client handoff, approval and recovery behavior
in [ACTIONS.md](ACTIONS.md). A client adapter describes how to follow that contract.

To add a client, register its short name, entry filename and local directory in
`clients.conf`. Add a matching Markdown file with skill invocation, a discovery
fallback and the independent review procedure. If the client can import files, also add
`<client>.imports.md` so the workspace entry loads the agreement, profile, README and roles
by itself. Keep permissions in the shared
contract. Client-specific syntax cannot grant permission to act.

Run `bash tools/test/run.sh test_lint test_new_project test_role_skills`.
Compare generated entries and test a fresh client session separately before
claiming support. Existing workspace entries are preserved. Generate into a
temporary workspace to review an upgrade and carry local edits forward.

Claude Code asks once per project, in an interactive session, to approve files outside the
workspace. Approve it, or the linked entry and the shared rules stay unloaded. Keep Workcraft
in a path without spaces, because an import path ends at a space.

## Choose a home before linking a role

Use a trusted, private shell settings file. Keep it outside disposable workspaces.
The project selects each role's home. Dotfiles may supply absolute device paths.
Keep the confirmed decision in Project Knowledge so deleting Leeway loses no rule.

For a team, set `MANAGER_HOME` to one folder outside the code workspace, overlay
and knowledge repo. Bootstrap asks on an interactive terminal when unset and stops
before writing in unattended mode. Save the choice in your own settings. Bootstrap
prints a separate activation command so you can inspect the target before linking.
Use a local checkout of the role skills in `ROLE_SKILLS_SRC` with a `skills/` folder.

```bash
bash core/scripts/new-project.sh "$HOME/team.env" --dry-run
bash core/scripts/new-project.sh "$HOME/team.env"
bash core/scripts/configure-role.sh "$HOME/team.env" manager codex
bash core/scripts/configure-role.sh "$HOME/team.env" manager claude
bash core/scripts/configure-role.sh "$HOME/team.env" review codex "$HOME/src/Review"
```

For an existing vault, use the role command directly with a separate settings file.
This selects the Vault Manager inside the vault. It does not bootstrap a vault or
create a product checkout.

```bash
WORKFLOW=notes-vault
PROJECT=Notes
SLUG=notes
VAULT="$HOME/Notes"
```

Set `MANAGER_HOME` inside that vault to override its root. For other roles, set
`DEV_HOME`, `WEB_DEV_HOME`, `COORDINATOR_HOME`, `REVIEW_HOME`, `FIX_HOME`,
`TEST_HOME` or `PR_HOME` to override the command's worktree argument.
Code roles still use their workspace entry and local checkout instructions. A
location changes neither permissions nor branch ownership. Manager and Coordinator
skills come from `management.conf`. Other roles use the workspace map or workflow
defaults. An explicit `ROLE_SKILLS_CONF` selects a trusted custom map.

Start in the selected home. Manager setup creates a local client entry and links
its skills. Existing custom entries are preserved. Exit 2 prints a block for review.
After approving it, incorporate the block locally and rerun. Check for device paths
before sharing an entry. Git excludes apply only to newly generated entries and
local links. Never commit a machine-specific path. Confirm role and skill discovery
in each client before relying on nested issue sessions.

Activation checks the source of each required role and project skill. A conflicting
folder, a broken link or two different sources for one name stops setup. Review
the reported paths, preserve local edits and resolve the conflict before retrying.
A successful link check verifies files on disk. Test discovery in the client separately.

When `KNOWLEDGE` is set, role activation requires the project's
`skills/<slug>-knowledge-resume/SKILL.md`. Restore a missing manifest at the
reported path and retry. Optional project skills can be omitted. A vault with
no configured Knowledge repo can still start independently.
