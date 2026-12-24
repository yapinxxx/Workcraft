# new-project.sh: both workflows bootstrap cleanly, never overwrite, and dry-run writes nothing.
. "$(dirname "$0")/lib.sh"
NP="$Repo/core/scripts/new-project.sh"

role_command() {
    local actual
    actual="$(awk -F '`' '/^`.*<worktree> <role>`/ { print $2 }' "$1")"
    [ "$actual" = "\"$Repo/core/scripts/role-skills.sh\" <worktree> <role>" ]
}

for wf in team-forge-pr solo-fork; do
    rm -rf "$HOME/src"
    Env="$(example_env "$wf")"
    check "$wf: bootstrap succeeds" bash "$NP" "$Env"
    Ov="$HOME/src/Acme-Overlay"; Ws="$HOME/src/Acme-Project"; Kn="$HOME/src/Acme-Knowledge"
    for f in README.md CLAUDE.md AGENTS.md ROLES.md HANDOFF.template.md role-skills.conf WORKFLOW-NOTES.md; do
        check "$wf: $f in overlay"          test -f "$Ov/$f"
        eq    "$wf: $f linked into workspace" "$Ov/$f" "$(readlink "$Ws/$f")"
    done
    check "$wf: overlay is a git repo"   test -d "$Ov/.git"
    check "$wf: .workcraft records source" grep -q "^source=$Repo$" "$Ov/.workcraft"
    check "$wf: worktree skill rendered" test -f "$Kn/skills/acme-worktree/SKILL.md"
    check "$wf: core skills rendered"    test -f "$Kn/skills/acme-workflow-feedback/SKILL.md"
    check "$wf: knowledge instructions rendered" test -f "$Kn/AGENTS.md"
    check "$wf: Codex gets the role rules" grep -q "The reviewer changes no code" "$Ws/AGENTS.md"
    eq "$wf: shared actions and rules match" \
        "$(sed -n '/^## Shared actions/,$p' "$Ws/AGENTS.md")" \
        "$(sed -n '/^## Shared actions/,$p' "$Ws/CLAUDE.md")"
    check "$wf: Claude adapter" grep -q '.claude/skills' "$Ws/CLAUDE.md"
    for f in README.md ROLES.md "$Repo/core/agreement/AGREEMENT.md" "$Repo/profile/PROFILE.md"; do
        check "$wf: Claude imports ${f##*/}" grep -qE "^- .*: @$f\$" "$Ws/CLAUDE.md"
    done
    eq "$wf: every import resolves" "4" "$(sed -n 's/^- .*: @//p' "$Ws/CLAUDE.md" |
        (cd "$Ov" && while read -r f; do [ ! -f "$f" ] || echo "$f"; done) | wc -l)"
    check_not "$wf: Codex entry has no import syntax" grep -qE '(^|[[:space:]])@[~/A-Z]' "$Ws/AGENTS.md"
    check "$wf: role script path is this checkout" role_command "$Ws/ROLES.md"
    for wrong in "$Repo/core/scripts/role-skills.sh/old" /old/role-skills.sh; do
        sed "s|$Repo/core/scripts/role-skills.sh|$wrong|" "$Ws/ROLES.md" > "$HOME/broken"
        echo "Note: $Repo/core/scripts/role-skills.sh" >> "$HOME/broken"
        check_not "$wf: wrong command rejected" role_command "$HOME/broken"
    done
    if [ "$wf" = team-forge-pr ]; then
        skill="$Kn/skills/acme-worktree/SKILL.md"
        echo "Owner note" >> "$skill"
        cp "$skill" "$HOME/wanted"
        sed -i 's|".*/core/scripts/link-config.sh"|~/github-project/workcraft/core/scripts/link-config.sh|' "$skill"
        cp "$skill" "$HOME/old"
        check_not "legacy command needs review" bash "$NP" "$Env" --dry-run
        check_not "legacy bootstrap stopped" bash "$NP" "$Env"
        check "old skill unchanged" cmp "$skill" "$HOME/old"
        sed -i "s|~/github-project/workcraft/core/scripts/link-config.sh|\"$Repo/core/scripts/link-config.sh\"|" "$skill"
        check "manual repair preserves edits" cmp "$skill" "$HOME/wanted"
        check "team dry run after repair" bash "$NP" "$Env" --dry-run
        for fence in '```' '~~~'; do
            {
                echo "${fence}text"
                grep '^4[.] Personal config,' "$HOME/old"
                echo "$fence"
            } >> "$skill"
        done
        cp "$skill" "$HOME/examples"
        check "fenced commands allow preview" bash "$NP" "$Env" --dry-run
        check "fenced commands allow setup" bash "$NP" "$Env"
        check "examples unchanged" cmp "$skill" "$HOME/examples"
        grep '^4[.] Personal config,' "$HOME/old" >> "$skill"
        check_not "active command after fences still blocked" bash "$NP" "$Env" --dry-run
        cp "$HOME/wanted" "$skill"
    fi
    check "$wf: Codex adapter" grep -q '.agents/skills' "$Ws/AGENTS.md"
    if [ "$wf" = team-forge-pr ]; then
        for client in CLAUDE AGENTS; do
            check "$client names a single external Manager" grep -qF 'one external Manager folder' "$Ws/$client.md"
            check "$client reads Coordinator handoffs" grep -qF "Coordinator's Outbox" "$Ws/$client.md"
        done
        check_not "no code-side Manager role" grep -Eq '^manager[[:space:]]' "$Ws/role-skills.conf"
        check_not "no legacy Manager path" grep -rF 'Acme-Manager/<Feature>' "$Ov" "$Kn"
    fi
    check "$wf: Codex resume skill reference rendered" grep -qF '$acme-knowledge-resume' "$Ws/AGENTS.md"
    check "$wf: Codex workspace skills link" bash "$Repo/core/scripts/role-skills.sh" "$Ws" none codex "$Kn"
    check "$wf: Codex resume skill available" test -f "$Ws/.agents/skills/acme-knowledge-resume/SKILL.md"
    eq    "$wf: no placeholder left" "" "$(grep -rl '{{[A-Z_]*}}' "$Ov" "$Kn" --exclude-dir=.git)"
    check "$wf: overlay records the workflow" grep -qx "WORKFLOW=$wf" "$Ov/project.env"
    eq    "$wf: rerun writes nothing" "" "$(bash "$NP" "$Env" | grep -E '^(wrote|linked)')"
done

# An existing real file in the workspace is reported and kept.
rm -rf "$HOME/src"; Env="$(example_env team-forge-pr)"
mkdir -p "$HOME/src/Acme-Project"; echo "mine" > "$HOME/src/Acme-Project/ROLES.md"
Out="$(bash "$NP" "$Env")"
check "existing ROLES.md reported" grep -q 'exists .*Acme-Project/ROLES.md' <<<"$Out"
eq    "existing ROLES.md kept" "mine" "$(cat "$HOME/src/Acme-Project/ROLES.md")"

# The project's identifiers reach the deny-list (env outside workcraft), once.
D="$HOME/.config/workcraft/deny-words"
check "deny-list created"        test -f "$D"
eq    "deny-list is private"     600 "$(stat -c %a "$D")"
check "project name denied"      grep -qxF '\bAcme\b' "$D"
check "short slug as whole word" grep -qxF '\bacme\b' "$D"
check "issue repo denied"        grep -qxF 'acme/app' "$D"
eq    "no duplicates on rerun"   1 "$(bash "$NP" "$Env" >/dev/null; grep -cxF '\bAcme\b' "$D")"
check "leak check now blocks the name" bash -c "grep -Eiqf <(grep -v '^#' '$D') <<<'notes about Acme'"
# Inside workcraft (the example itself): deny-list untouched.
rm -rf "$HOME/src" "$D"
check "example env inside workcraft runs" bash "$NP" "$Repo/projects/example/project.env"
check_not "example leaves the deny-list alone" test -e "$D"

# Dry run writes nothing.
rm -rf "$HOME/src"
check "dry run succeeds" bash "$NP" "$Env" --dry-run
check_not "dry run wrote nothing" test -e "$HOME/src"

# Bad input is refused.
sed 's/^WORKFLOW=.*/WORKFLOW=nope/' "$Env" > "$HOME/bad.env"
check_not "unknown workflow refused" bash "$NP" "$HOME/bad.env"
grep -v '^SLUG=' "$Env" > "$HOME/noslug.env"
check_not "missing SLUG refused" bash "$NP" "$HOME/noslug.env"
done_test
