. "$(dirname "$0")/lib.sh"
Setup="$Repo/core/scripts/new-project.sh"
Env="$(example_env team-forge-pr)"
for workflow in team-forge-pr solo-fork; do
    Env="$(example_env "$workflow")"
    A="$HOME/$workflow A"
    B="$HOME/$workflow B"
    check "$workflow bootstrap A" env HOME="$A" bash "$Setup" "$Env"
    check "$workflow current paths" env HOME="$A" bash "$Setup" "$Env" --check-paths
    feedback="$A/src/Acme-Knowledge/skills/acme-workflow-feedback/SKILL.md"
    cp "$feedback" "$HOME/original"
    sed -i 's/^Leeway `/overlay `/' "$feedback"
    echo 'Owner edit' >> "$feedback"
    cp "$feedback" "$HOME/legacy"
    check "$workflow old label, same path" env HOME="$A" bash "$Setup" "$Env" --check-paths
    check "$workflow upgrade rerun" env HOME="$A" bash "$Setup" "$Env"
    check "$workflow feedback preserved" cmp "$feedback" "$HOME/legacy"
    sed -i '/^overlay `/s|Acme-Leeway|Acme-Leeway-old|' "$feedback"
    grep '^overlay `' "$HOME/legacy" | sed 's/^overlay /Leeway /' >> "$feedback"
    check_not "$workflow current label cannot hide stale old path" env HOME="$A" bash "$Setup" "$Env" --check-paths
    cp "$HOME/original" "$feedback"
    mkdir -p "$B/src"
    cp -R "$A/src/Acme-Knowledge" "$B/src/"
    manifest="$B/src/Acme-Knowledge/skills/acme-knowledge-resume/SKILL.md"
    echo "owner edit" >> "$manifest"
    before="$(cksum "$manifest")"
    if HOME="$B" bash "$Setup" "$Env" --check-paths >"$HOME/log" 2>&1; then
        fail "$workflow stale paths accepted"
    fi
    eq "$workflow detects five stale skills" 5 "$(grep -c '^Review paths in ' "$HOME/log")"
    check_not "$workflow refuses stale rerun" env HOME="$B" bash "$Setup" "$Env"
    eq "$workflow local edit preserved" "$before" "$(cksum "$manifest")"
    check_not "$workflow no setup writes" test -e "$B/src/Acme-Leeway"
    sed -i "s|$A/|$B/|g" "$B"/src/Acme-Knowledge/skills/*/SKILL.md
    check "$workflow paths corrected" env HOME="$B" bash "$Setup" "$Env" --check-paths
    skill="$B/src/Acme-Knowledge/skills/acme-worktree/SKILL.md"
    workspace="$B/src/Acme-Project"
    echo "Owner note: \`$workspace\`" >> "$skill"
    check "$workflow valid note" env HOME="$B" bash "$Setup" "$Env" --check-paths
    echo '
```text
Paths are relative to `/example`.
```' >> "$skill"
    check "$workflow ignores fenced example" env HOME="$B" bash "$Setup" "$Env" --check-paths
    cp "$skill" "$HOME/good"
    for target in "$workspace/old" /stale/device; do
        for field in '^description:' '^Paths are relative'; do
            sed "/$field/s|$workspace|$target|" "$HOME/good" > "$skill"
            echo '## Owner notes' >> "$skill"
            grep "$field" "$HOME/good" >> "$skill"
            cp "$skill" "$HOME/stale"
            check_not "$workflow rejects $field $target" env HOME="$B" bash "$Setup" "$Env" --check-paths
            check_not "$workflow blocks bootstrap" env HOME="$B" bash "$Setup" "$Env"
            check "$workflow keeps owner note" cmp "$skill" "$HOME/stale"
        done
    done
done
done_test
