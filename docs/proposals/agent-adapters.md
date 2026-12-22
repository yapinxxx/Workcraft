# Agent adapters: shared skills, one adapter per agent

## Problem

Workcraft now serves two agents, Claude Code and Codex, and will
likely serve more. Each agent has its own setup: its own entry file (`CLAUDE.md`, `AGENTS.md`),
its own skill folder (`.claude/skills`, `.agents/skills`) and its own tools. The skills are
meant to be shared, but they are not written that way yet:

- some skills name one agent's files or paths: `core/skills/workflow-feedback/SKILL.md:31` and
  `core/skills/knowledge-resume/SKILL.md:28` name only `CLAUDE.md`; the team-forge-pr worktree
  skill pointed to `~/.claude/projects/…`, and the Codex branch removed that hint instead of
  keeping it for Claude Code;
- two skills ask for a "subagent" (`workflow-feedback`'s crossing check, `knowledge-closeout`'s
  recovery test). Both have a manual fallback, but how to start one differs per agent, and the
  skill cannot say how without naming one agent's tool;
- the role rules are written twice per workflow (`CLAUDE.template.md`, `AGENTS.template.md`),
  held together only by a lint test;
- the evals run only with `claude plugin eval`, so nothing shows a skill works in Codex.

Agents change often: new tools, new folders, new ways to run sub-agents. A skill describes how
the project works, and that changes rarely. Today both live in the same text, so every agent
update risks touching every skill.

## Proposal

Split what a skill means from how an agent carries it out.

| Layer | Holds | Changes |
|---|---|---|
| **Skill** | The concept: what to do and why, in plain actions | Rarely |
| **Action list** | The few actions whose *how* differs between agents | Only when a skill meets a real agent difference |
| **Adapter**, one per agent | How this agent carries out each listed action: its tools, folders, how it runs scripts | Often, with the agent |

```mermaid
flowchart LR
    S["Skill<br/>(concept, shared)"] -->|"uses a listed action"| L["Action list<br/>core/agents/ACTIONS.md"]
    L --> AC["Adapter: Claude Code<br/>core/agents/claude-code.md"]
    L --> AX["Adapter: Codex<br/>core/agents/codex.md"]
    AC -->|"linked by role-skills.sh"| C[".claude/"]
    AX -->|"linked by role-skills.sh"| X[".agents/"]
    EC["CLAUDE.md"] -. "read your adapter" .-> C
    EX["AGENTS.md"] -. "read your adapter" .-> X
```

- **Skills stay concept-only.** A skill never names a tool or an agent-only path. Ordinary work
  (read, search, edit, decide what to look at) is left to the agent; the skill just says "find
  the related notes" or "check the diff".
- **The action list is small** and covers only actions where agents differ and a skill would
  otherwise name one agent's tool. A first list:
  - ask the owner and wait for the answer;
  - have a reader with no context check something (the crossing check);
  - hand work to another agent;
  - where the agent keeps its per-path data (sessions, memory).
  It grows only when a skill meets a new real difference: one line in the list, one entry per
  adapter.
- **Each adapter** starts with the agent version and the date it was last checked, then has
  one entry per listed action. An entry may say "not available here; do this instead", but it
  may not be missing.
- **One source, linked into each agent's folder.** Adapters live in `core/agents/`;
  `role-skills.sh` links the right one into `.claude/` or `.agents/`, as it already does for
  skills. Each entry file tells its agent to read its adapter, the way Superpowers' "Platform
  Adaptation" section does.
- **The rules are written once.** Each workflow keeps its rules in one `RULES.template.md`;
  `new-project.sh` renders them into both `CLAUDE.md` and `AGENTS.md`. Codex cannot follow
  `@` imports, so the text is rendered, not imported. This replaces the duplicated `## Rules`
  sections and their lint test.

### The audit

| # | Checks | Runs |
|---|---|---|
| 1 | No skill names a tool or an agent-only path (a pattern list, like `leak-check.sh`) | `tools/test/run.sh` |
| 2 | Where a skill needs something agent-specific, it uses a listed action | `tools/test/run.sh` |
| 3 | Every adapter has an entry for every listed action | `tools/test/run.sh` |
| 4 | Each adapter's checked version is still the installed agent's version | weekly check |
| 5 | Each entry file points to its adapter, and the adapter is linked into the agent's folder | `tools/test/run.sh` |
| 6 | The same eval cases pass with each agent | when an adapter changes or an agent is upgraded |

Checks 1–3 and 5 are quick scripts. Check 6 is the only costly one.

## Changes in workcraft

- New `core/agents/`: `ACTIONS.md`, `claude-code.md`, `codex.md`, and a `README.md` on how to
  add an agent.
- `core/scripts/role-skills.sh`: links the agent's adapter next to its skills.
- `workflows/*/`: `RULES.template.md` replaces the `## Rules` sections; `CLAUDE.template.md`
  and `AGENTS.template.md` keep only what is agent-specific plus the rendered rules.
- `core/scripts/new-project.sh`: renders the rules into both entry files.
- Skills: replace agent-specific wording with listed actions:
  - `core/skills/workflow-feedback/SKILL.md:31`, `core/skills/knowledge-resume/SKILL.md:28`:
    the entry file, not `CLAUDE.md` alone;
  - the "subagent" steps in `workflow-feedback` and `knowledge-closeout`: the "reader with no
    context" action;
  - `workflows/team-forge-pr/skills/worktree/SKILL.md`, moving a worktree: the "per-path data"
    action, which brings back the hint for Claude Code.
- `tools/test/`: checks 1–3 and 5; `tools/evals/run.sh`: an agent option for check 6.
- `knowledge-closeout` weekly check: check 4.

## Not adopted

- **A closed list of every action a skill may use:** skills would need an entry for every
  ordinary step, agents would follow steps instead of using judgment, and no new skill could
  say anything until the list grew.
- **Adapters inside each skill** (Superpowers keeps one reference file per agent in a skill):
  Workcraft's skills share the same few actions, so one agent update would touch every skill.
- **`CLAUDE.md` as a symlink to `AGENTS.md`:** leaves no place for Claude-only lines or `@`
  imports.
- **An outside sync tool** (e.g. agentsync): one more dependency for what `new-project.sh` and
  `role-skills.sh` already do.

## Not yet tested

- A real Codex session reading its adapter and following a skill through it.
- How Codex's non-interactive mode loads skills, which check 6 needs.
- Reading an agent's version reliably for check 4.

## Builds on

`feat/codex-support` (the `AGENTS.md` templates and the `codex` mode of `role-skills.sh`). [Leeway](leeway.md) can render client instructions from these shared rules.
After regeneration, each client must still resolve the same external Manager folder and use
the Coordinator’s Outbox for handoffs.

## References

- [obra/superpowers](https://github.com/obra/superpowers): one shared skill text, one
  reference file per agent ("Platform Adaptation"), and the rule that every skill change must
  work on every supported agent.
- [Agent Skills specification](https://agentskills.io/specification): only `name` and
  `description` are safe in every agent; `allowed-tools` is experimental.
- [vercel-labs/skills](https://github.com/vercel-labs/skills): one skill source installed into
  each agent's own folder.
