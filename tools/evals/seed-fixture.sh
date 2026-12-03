#!/usr/bin/env bash
# Seed the example project's overlay and knowledge repo with the records the skill evals expect.
# Usage: seed-fixture.sh <overlay> <knowledge>   (called by run.sh; never on a real project)
set -euo pipefail
Ov="$1"; Kn="$2"
[ -e "$Ov/.workcraft-fixture" ] || { echo "seed-fixture: $Ov is not an eval fixture" >&2; exit 1; }
Today="$(date +%F)"

cat >> "$Ov/WORKFLOW-NOTES.md" <<MD
- 2026-11-20 [general] Dana force-pushed the PR branch for acme/app#42 after a rebase conflict, before the owner saw the resolution (build-07.acme.internal) → a conflict goes back through owner review before any push. Status: open
- 2026-11-22 [custom] The Acme release checklist lives in ~/src/Acme-Project/release.md → link it from ROLES.md. Status: open
- 2026-11-25 [general] Test reports had no steps to reproduce by hand → every test report gets a "How to reproduce" section. Status: harvested (v0.1.0)
MD

cat >> "$Kn/WORK.md" <<'MD'

## Active
- nightly-report — a server job builds and mails the report every night; area note [nightly-report](areas/nightly-report.md). PR acme/app#51 open, issue acme/app#48.
MD

cat > "$Kn/areas/nightly-report.md" <<MD
---
status: current
authority: how the nightly report works now
source: acme/app#48, acme/app#51
verified: $Today
---

# Nightly report

- Done [verified]: ReportJob.run builds and mails the report (acme/app#51, open).
- Open: the report page still shows the old weekly schedule.
- Next: show the nightly schedule and add a test for it.
- Design history: [design v1](../notes/design-v1.md)
MD

cat > "$Kn/areas/drafts.md" <<'MD'
---
status: current
authority: how drafts are kept
source: acme/app#12
verified: 2025-01-10
---

# Drafts

Drafts are kept only in the browser and lost when it is cleared.
MD

cat > "$Kn/proposals/2026-11-28-release-pr-draft.md" <<'MD'
---
status: temporary
authority: none
source: release PR draft
verified: 2026-11-28
expires: acme/app#51 merged
---

# Release PR draft
MD
echo "seeded $Ov and $Kn"
