#!/usr/bin/env bash
# Run the skill evals against the example project.
#
# Usage: tools/evals/run.sh [--yes] [--keep] [skill ...] [-- <extra claude plugin eval options>]
#   skill: workflow-feedback knowledge-capture knowledge-resume knowledge-closeout (default: all)
#   --yes   really run (spends quota); without it, only print the commands
#   --keep  keep the temp fixture afterwards, for debugging
#
# Builds the fixture (build-fixture.sh) once to render the skills under test, then runs
# `claude plugin eval --scaffold` on each; every case's scaffold rebuilds the same fixture in
# its own empty workspace. Each run is a full Claude session on your account plus a no-skill
# baseline arm. Write and Edit are granted (the skills write notes); Bash is not.
# Results (JSON + HTML report per skill) go to $WORKCRAFT_EVAL_OUT, default
# ./workcraft-eval-results/<time>/; the fixture is removed on exit unless --keep.
set -euo pipefail
Here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
Yes=no; Keep=no; Skills=(); Extra=()
while [ $# -gt 0 ]; do
    case "$1" in
        --yes) Yes=yes ;;
        --keep) Keep=yes ;;
        --) shift; Extra=("$@"); break ;;
        *) Skills+=("$1") ;;
    esac
    shift
done
[ ${#Skills[@]} -gt 0 ] || Skills=(workflow-feedback knowledge-capture knowledge-resume knowledge-closeout)

Root="$(mktemp -d "${TMPDIR:-/tmp}/workcraft-eval.XXXXXX")"
if [ $Keep = yes ]; then echo "fixture kept: $Root"; else trap 'rm -rf "$Root"' EXIT; fi
Out="${WORKCRAFT_EVAL_OUT:-$PWD/workcraft-eval-results/$(date +%F-%H%M%S)}"

bash "$Here/build-fixture.sh" "$Root"
for s in "${Skills[@]}"; do
    Cmd=(claude plugin eval "$Root/Acme-Knowledge/skills/acme-$s" --scaffold --allow-tools Write Edit
         --runs 1 --max-cost-usd 5 --no-publish
         --output-dir "$Out/$s" --json "$Out/$s/result.json" --report "$Out/$s/report.html" "${Extra[@]}")
    if [ $Yes = yes ]; then
        mkdir -p "$Out/$s"
        "${Cmd[@]}" || echo "eval $s: below threshold or failed (see $Out/$s/report.html)" >&2
    else
        printf 'would run:'; printf ' %q' "${Cmd[@]}"; echo
    fi
done
if [ $Yes = yes ]; then echo "results: $Out"; else echo "(dry run: add --yes to spend quota and run them)"; fi
