---
type: regex
target: { source: file, path: Acme-Overlay/WORKFLOW-NOTES.md }
pattern: '\[general\].*Status: proposed'
flags: i
match: contains
weight: 1
---
