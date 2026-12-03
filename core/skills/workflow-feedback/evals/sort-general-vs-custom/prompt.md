---
tags: [workflow-feedback]
max_turns: 25
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
---

Two things went wrong this week, note them for the workflow:

1. The reviewer only looked at the last commit of the branch and missed a bug in an earlier one. Reviews should always cover the whole range from the merge base.
2. Our nightly build job `nightly-{{SLUG}}` has to be run by the tester before every PR, and nobody did it.
