---
type: regex
target: { source: file, path: Acme-Overlay/WORKFLOW-NOTES.md }
pattern: '\[general\].*(merge.base|whole range).*Status: open'
flags: i
match: contains
weight: 1
---
