# knowledge_check.py on a knowledge repo bootstrapped from the example project.
. "$(dirname "$0")/lib.sh"
bash "$Repo/core/scripts/new-project.sh" "$(example_env team-forge-pr)" >/dev/null || { fail "bootstrap"; done_test; }
Kn="$HOME/src/Acme-Knowledge"; Sk="$HOME/.claude/skills/acme"
kc() { (cd "$Kn" && python3 -I skills/acme-knowledge-closeout/scripts/knowledge_check.py "$@"); }
count() { grep -m1 "^## $1:" <<<"$Out" | sed 's/.*: //; s/ .*//'; }

Out="$(kc)"
eq "fresh repo: no header problems" 0 "$(count 'no header')"
eq "fresh repo: no broken links" 0 "$(count 'broken link')"
check "unlinked skills reported" grep -q '^## skill links: BROKEN' <<<"$Out"

mkdir -p "$Sk"; for s in "$Kn"/skills/*; do ln -sfn "$s" "$Sk/"; done
check "linked skills OK" grep -q '^## skill links: OK' <<<"$(kc)"

cat > "$Kn/areas/old.md" <<'MD'
---
status: current
verified: 2000-01-01
---
See [missing](nothing-here.md) and [web](https://example.invalid).
MD
printf 'no front matter\n' > "$Kn/areas/bare.md"
printf -- '---\nstatus: temporary\nexpires: when the PR merges\n---\n' > "$Kn/areas/tmp.md"
printf -- '---\nstatus: superseded\n---\n' > "$Kn/decisions/gone.md"
printf '\n- in progress: acme/app#7 and #12\n' >> "$Kn/WORK.md"
Out="$(kc)"
eq "stale verified date found"        1 "$(count stale)"
eq "missing front matter found"       1 "$(count 'no header')"
eq "temporary doc listed"             1 "$(count temporary)"
eq "superseded without target found"  1 "$(count 'superseded w/o target')"
eq "only the local broken link found" 1 "$(count 'broken link')"
check "WORK.md refs listed" grep -q 'acme/app#7' <<<"$Out"
eq "--days widens the window" 0 "$(Out="$(kc --days 100000)"; count stale)"
done_test
