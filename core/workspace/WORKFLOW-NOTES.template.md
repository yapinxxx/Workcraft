# {{PROJECT}} workflow notes

Findings about the **workflow itself** (roles, gates, skills, scripts, rules), noticed while
working on {{PROJECT}}. Not product bugs, not knowledge about the code: those go to the knowledge
repo. Kept by the `{{SLUG}}-workflow-feedback` skill; harvested into workcraft
(`{{WORKCRAFT}}`) on the weekly check and at the project's end.

Started from workcraft {{WORKCRAFT_VERSION}} on {{TODAY}}.

## Format

```
- <date> [general|custom] <what happened> → <the change>. Status: <status> (<where>)
```

| Tag | Meaning | Goes to |
|---|---|---|
| `[general]` | Would help any similar project | workcraft, rewritten without project details |
| `[custom]` | Fits only {{PROJECT}} | This project's copy in the overlay `{{OVERLAY}}` (`ROLES.md`, `CLAUDE.md`) or a knowledge-repo skill |

| Status | Meaning |
|---|---|
| `open` | Noted, nothing done yet |
| `applied` | `[custom]`: changed in this workspace (say which file) |
| `proposed` | `[general]`: rewritten proposal shown to the owner |
| `approved` | `[general]`: owner said yes; waits at least 7 days, then a second check before it goes into workcraft |
| `harvested` | `[general]`: committed to workcraft (say the version or commit subject) |
| `dropped` | Owner decided against it (say why, so it is not proposed again) |

## Notes

