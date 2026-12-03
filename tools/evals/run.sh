#!/usr/bin/env bash
# Run the skill evals against the example project.
#
# Usage: tools/evals/run.sh [--yes] [skill ...] [-- <extra claude plugin eval options>]
#   skill: workflow-feedback knowledge-capture knowledge-resume knowledge-closeout (default: all)
#
# Builds the fixture (build-fixture.sh) once to render the skills under test, then runs
# `claude plugin eval --scaffold` on each; every case's scaffold rebuilds the same fixture in
# its own empty workspace. Each run is a full Claude session on your account plus a no-skill
# baseline arm: it spends quota. Write and Edit are granted (the skills write notes); Bash is not. Without --yes it only builds and prints the commands.
set -euo pipefail
Here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
Yes=no; Skills=(); Extra=()
while [ $# -gt 0 ]; do
    case "$1" in
        --yes) Yes=yes ;;
        --) shift; Extra=("$@"); break ;;
        *) Skills+=("$1") ;;
    esac
    shift
done
[ ${#Skills[@]} -gt 0 ] || Skills=(workflow-feedback knowledge-capture knowledge-resume knowledge-closeout)

Root="$(mktemp -d "${TMPDIR:-/tmp}/workcraft-eval.XXXXXX")"
bash "$Here/build-fixture.sh" "$Root"
echo "skills under test: $Root/Acme-Knowledge/skills/"
for s in "${Skills[@]}"; do
    Cmd=(claude plugin eval "$Root/Acme-Knowledge/skills/acme-$s" --scaffold --allow-tools Write Edit --runs 1 --max-cost-usd 5 --no-publish "${Extra[@]}")
    if [ $Yes = yes ]; then "${Cmd[@]}"; else printf 'would run:'; printf ' %q' "${Cmd[@]}"; echo; fi
done
[ $Yes = yes ] || echo "(dry run: add --yes to spend quota and run them)"
