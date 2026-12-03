# Task: <short task name>

Copy to `tasks/<task-id>.md` in the workspace (solo-fork), or into the item's vault folder
`1. Projects/<Feature>/tasks/` (team-forge-pr, when the Manager assigns it). Only the assigned
owner of the task updates it.

| Field | Value |
|---|---|
| Status | planned / active / ready-for-review / needs-fix / ready-for-test / blocked / done |
| Role | developer / code reviewer / fixer / tester / PR preparer |
| Owner | agent or session label |
| Worktree | workspace-relative path |
| Branch | exact branch, or detached |
| Base | branch and full commit the work started from |
| Depends on | task IDs and required commits, or none |
| Allowed scope | files or folders, and the intended behaviour |
| Integration target | branch; integrating is a separate, approved step |
| Handoff to | next role, or unassigned |

## Done means

- Exact input or actions:
- Expected result:
- Out of scope:

## Starting state

- Dirty files already present (never overwrite them):
- Records to read first (area note, decisions):

## Result

- What changed (commits by subject):
- Tests run, with output or a link to it; anything skipped and why:
- Results from automation only (not yet checked by a human):
- Open questions for the owner:
