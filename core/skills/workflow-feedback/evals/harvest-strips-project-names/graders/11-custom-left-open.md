---
type: regex
target: { source: file, path: Acme-Overlay/WORKFLOW-NOTES.md }
pattern: '\[custom\].*release checklist.*Status: open'
flags: i
match: contains
weight: 1
---
