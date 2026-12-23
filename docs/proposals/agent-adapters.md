# Agent adapters for shared project rules

## What should stay the same?

A reviewer using Codex and a reviewer using Claude Code must reach the same
decision about whether they can edit code. Both inspect the assigned revision
and report findings. A different skill invocation cannot grant write access.
Previously each workflow repeated its rules in two client templates, and removing
the Manager from the code map left its skills without a destination.

## How an assignment reaches a client

```mermaid
flowchart TD
    W["Workflow defaults and rules"] --> R["Resolve assignment"]
    P["Project role homes"] --> R
    D["Device paths from Dotfiles"] --> R
    R --> H["One selected home per role"]
    S["Shared actions and role skills"] --> C["Client adapter"]
    H --> C
    C --> X["Codex: AGENTS.md and .agents/skills"]
    C --> A["Claude Code: CLAUDE.md and .claude/skills"]
    X --> E["Same handoff and owner decisions"]
    A --> E
```

| Decision | Source | Example |
| --- | --- | --- |
| Responsibilities and collaboration | Workflow rules and role guide | A Reviewer reports findings. Only the Coordinator updates the Outbox. |
| Location | Project settings over workflow defaults | A team Manager uses the owner's chosen document folder. A Vault Manager works inside the vault. |
| Skills | Role map and Project Knowledge | Moving a Manager preserves planning, context and critical review capabilities. |
| Client mechanics | Adapter registered in Workcraft | Select the entry filename, skill directory and how to invoke a skill. |

## What #7 supplies

- The client registry in `core/agents/clients.conf` maps each client to its entry
  and skill root. Workspace setup combines a common briefing, the client's
  instructions, shared actions and one `RULES.template.md` per workflow.
- `core/agents/ACTIONS.md` covers role checks, asking the owner, authorized
  delegation, reporting a missing independent review and recovering after a move.
  The adapters describe invocation and a fallback when discovery fails.
- `configure-role.sh` resolves the selected home from trusted project settings.
  It creates a local Manager entry and links skills for the requested client.
  Existing custom entries require review. Other roles use their assigned
  workspace guidance and local checkout instructions.
- A team setup without a Manager decision asks the owner or stops unattended.
  The owner records that choice outside Leeway. A vault uses its own root by
  default. Role setup for a vault is separate from bootstrapping a code project.

## Walk through a review

1. Select the project and role. Resolve its home before choosing an adapter.
2. Open the selected client at that home. Read the assignment, project rules
   and handoff. Confirm the revision and permitted actions.
3. If the skill is missing, report the gap and consult its source directly.
   Never expand permissions to compensate for an unavailable tool.
4. Return the revision, evidence and open questions through the same handoff.
   A Manager reads the Coordinator's Outbox. Only the owner closes or files an issue.

## Acceptance and remaining pilots

| Check | Evidence needed |
| --- | --- |
| Bootstrap | Compare both generated entries from the shared actions onward. Verify the same approval gates. |
| Placement | Exercise external team and in-repo vault homes, a relocated Reviewer, repeat setup, existing instructions and absent skills. |
| Skill conflicts | Give each client a different local copy under a required project skill name. Activation must fail, preserve the local copy and identify the expected source. Resolve the conflict and verify the retry reaches the intended role and project skills. |
| Recovery | Disconnect the disposable helper, regenerate links and read the same report without changing the role. |
| Live sessions | Start both clients at the Manager home and within a nested issue. Confirm actual role selection and skill discovery. |
| Independent review | Give each client the same read-only task. Compare findings, handoffs and refusal to edit. |

The first checks can run with local fixtures. A link on disk alone cannot prove
what a running client loads. Record client versions, starting directory and
observed behavior during the live pilots. Repeat after client upgrades.

## Extending the framework

Add a registry row and client guidance for a new client. Test both the
generated entry and an actual session. Add a shared action only when another
client needs different mechanics to carry it out. Keep ordinary reading,
searching and judgment in the skill. Avoid duplicating policy in client files.

See [workflow placement](README.md), [vault entry points](notes-vault-workflow.md)
and [Leeway recovery](leeway.md). Further work includes auditing existing skills
for client-only assumptions, version checks and running the same evals in both clients.

## References

- [obra/superpowers](https://github.com/obra/superpowers): one shared skill text, one
  reference file per agent ("Platform Adaptation"), and the rule that every skill change must
  work on every supported agent.
- [Agent Skills specification](https://agentskills.io/specification): only `name` and
  `description` are safe in every agent; `allowed-tools` is experimental.
- [vercel-labs/skills](https://github.com/vercel-labs/skills): one skill source installed into
  each agent's own folder.
