. "$(dirname "$0")/lib.sh"
Setup="$Repo/core/scripts/new-project.sh"
Env="$(example_env team-forge-pr)"
for workflow in team-forge-pr solo-fork; do
    Env="$(example_env "$workflow")"
    A="$HOME/$workflow A"
    B="$HOME/$workflow B"
    check "$workflow bootstrap A" env HOME="$A" bash "$Setup" "$Env"
    check "$workflow current paths" env HOME="$A" bash "$Setup" "$Env" --check-paths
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
    check_not "$workflow no setup writes" test -e "$B/src/Acme-Overlay"
    sed -i "s|$A/|$B/|g" "$B"/src/Acme-Knowledge/skills/*/SKILL.md
    check "$workflow paths corrected" env HOME="$B" bash "$Setup" "$Env" --check-paths
done
done_test
