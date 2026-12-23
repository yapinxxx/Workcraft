#!/usr/bin/env bash
# Build the seeded example project in <dir> (default: the current directory) with relative
# paths, so skills rendered from it point into whatever folder the eval run starts in.
# Usage: build-fixture.sh [<dir>]   (run.sh, and each eval case's scaffold script)
set -euo pipefail
Repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "${1:-.}"
export WORKCRAFT_DENY="$PWD/.fixture-deny"   # never touch the owner's real deny-list
sed -e 's|^\([A-Z_]*\)=\$HOME/src/|\1=./|' -e 's|^VAULT=.*|VAULT=$PWD/Notes|' \
    -e 's|^SKILLS_DIR=.*|SKILLS_DIR=./skills|' "$Repo/projects/example/project.env" > acme.env
mkdir -p Acme-Overlay && touch Acme-Overlay/.workcraft-fixture
bash "$Repo/core/scripts/new-project.sh" acme.env >/dev/null
bash "$Repo/tools/evals/seed-fixture.sh" Acme-Overlay Acme-Knowledge >/dev/null
for r in Acme-Overlay Acme-Knowledge; do
    git -C "$r" add -A && git -C "$r" -c user.name=fixture -c user.email=fixture@example.invalid commit -qm fixture
done
