---
type: regex
target: { source: file, path: Acme-Leeway/WORKFLOW-NOTES.md }
pattern: '\[custom\].*nightly.*Status: open'
flags: i
match: contains
weight: 1
---
