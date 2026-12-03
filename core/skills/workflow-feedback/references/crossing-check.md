# Crossing check: may this rule enter workcraft?

Used in harvest step 3 of the workflow-feedback skill. A rule from a private project enters
workcraft only if it passes both parts. When in doubt, it stays `[custom]`.

## Part 1 — what may cross (allow-list)

Only rules about **how people and agents work**:

| May cross | Never crosses, however it is worded |
|---|---|
| Roles, handoffs, who decides what | Product behaviour, features, limits, settings, default values |
| Review, test and approval gates | Architecture, module or service names, data models, APIs |
| Git and worktree steps, branch and commit habits | Customers, partners, users, their data or processes |
| Reporting, note-taking and knowledge habits | Security findings, weaknesses, incidents, how something was attacked |
| Agent working rules, safety rules, tool usage in general | Numbers from the project: sizes, timings, prices, versions, dates, counts |
| The *kind* of project ("a team product with reviewed PRs") | Plans, schedules, release contents, anything not yet public |

If the rule cannot be stated without something from the right column, it is not a workflow rule.

## Part 2 — review without project context

The agent that wrote the proposal knows the project and cannot judge what a stranger would
learn. So a **fresh reviewer that sees only the proposed text** answers these questions. Give
it the text and this checklist, nothing else: no file paths, no project name, no notes.

1. Could someone guess the employer, product, customer, team or person from it? Quote the words.
2. Does it reveal anything from the right column of Part 1, even indirectly (an example, a
   function name, a number, a symptom of a product bug)?
3. Does it make sense on its own? A rule that needs the project to be understood is too specific.
4. Verdict: `pass`, or `fix: <what to remove or generalise>`.

In Claude Code: one subagent per batch, its prompt = the checklist + the proposed rules only.
Without subagents: the owner reads the checklist against each rule before approving.

Record the verdict in the notes line: `Status: proposed (crossing check: pass)`. The check runs
again after the cooling-off, on the approved text, before it enters workcraft.
