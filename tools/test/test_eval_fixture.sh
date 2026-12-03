# The eval fixture builds, seeds, and is the only thing seed-fixture.sh will touch.
. "$(dirname "$0")/lib.sh"
F="$HOME/fx"; mkdir -p "$F"
check "fixture builds" bash "$Repo/tools/evals/build-fixture.sh" "$F"
check "seeded general note" grep -q '\[general\].*Status: open' "$F/Acme-Overlay/WORKFLOW-NOTES.md"
check "seeded area note"    test -f "$F/Acme-Knowledge/areas/nightly-report.md"
eq    "fixture committed clean" "" "$(git -C "$F/Acme-Knowledge" status --short)"
check "skills point into the run folder" grep -q '`\./Acme-Overlay/WORKFLOW-NOTES.md`' \
    "$F/Acme-Knowledge/skills/acme-workflow-feedback/SKILL.md"
for c in "$F"/Acme-Knowledge/skills/*/evals/*/; do
    n="$(basename "$c")"
    check "$n: case.yaml, prompt, graders" test -f "$c/case.yaml" -a -f "$c/prompt.md" -a -d "$c/graders"
    check "$n: scaffold rebuilds in an empty dir" bash -c "mkdir -p '$HOME/ws-$n' && cd '$HOME/ws-$n' && bash '$c/scaffold.sh' && test -f Acme-Knowledge/WORK.md"
done
mkdir -p "$HOME/real/ov" "$HOME/real/kn"
check_not "seed refuses a non-fixture overlay" bash "$Repo/tools/evals/seed-fixture.sh" "$HOME/real/ov" "$HOME/real/kn"
mkdir -p "$HOME/t"
check "run.sh dry run prints the commands" bash -c "TMPDIR='$HOME/t' bash '$Repo/tools/evals/run.sh' workflow-feedback | grep -q 'would run: claude plugin eval'"
eq    "run.sh removes its fixture" "" "$(ls -A "$HOME/t")"
check "run.sh --keep keeps it" bash -c "TMPDIR='$HOME/t' bash '$Repo/tools/evals/run.sh' --keep workflow-feedback >/dev/null && ls -d '$HOME'/t/workcraft-eval.*"
done_test
