# Exercise both client adapters at project-selected homes without a live session.
. "$(dirname "$0")/lib.sh"
Setup="$Repo/core/scripts/configure-role.sh"
Bootstrap="$Repo/core/scripts/new-project.sh"
Env="$(example_env team-forge-pr)"
export ROLE_SKILLS_SRC
ROLE_SKILLS_SRC="$(fake_skills)"
for skill in planning-and-task-breakdown context-engineering doubt-driven-development; do
    mkdir -p "$ROLE_SKILLS_SRC/skills/$skill"
    echo "# $skill" > "$ROLE_SKILLS_SRC/skills/$skill/SKILL.md"
done
grep -v '^MANAGER_HOME=' "$Env" > "$HOME/missing.env"
check_not "unattended setup requires a decision" bash "$Bootstrap" "$HOME/missing.env" </dev/null
check_not "missing decision leaves no workspace" test -e "$HOME/src"
check_not "refuse code-side Manager" env MANAGER_HOME="$HOME/src/Acme-Project/App" bash "$Bootstrap" "$HOME/missing.env"
check "bootstrap project" bash "$Bootstrap" "$Env"
sed 's/^LEEWAY=/OVERLAY=/' "$HOME/missing.env" > "$HOME/legacy.env"
echo 'MANAGER_HOME="$OVERLAY/Manager"' >> "$HOME/legacy.env"
echo 'SLUG=legacy' >> "$HOME/legacy.env"
echo 'unset KNOWLEDGE' >> "$HOME/legacy.env"
if "$Setup" "$HOME/legacy.env" manager codex >"$HOME/legacy.log" 2>&1; then
    fail "legacy team settings accepted"
fi
check "explain key migration" grep -Fq 'Rename OVERLAY to LEEWAY' "$HOME/legacy.log"
check_not "no legacy Manager writes" test -e "$HOME/src/Acme-Leeway/Manager"
check_not "reject nested Manager after migration" env MANAGER_HOME="$HOME/src/Acme-Leeway/Manager" "$Setup" "$HOME/missing.env" manager codex
repo "$HOME/Notes"
Mgr="$HOME/Notes/1. Projects/Acme-Manager"
check_not "unknown client" "$Setup" "$Env" manager other
check "external Manager setup" "$Setup" "$Env" manager codex
check "second client" "$Setup" "$Env" manager claude
check "Manager rerun" "$Setup" "$Env" manager codex
for dir in .agents .claude; do
    check "Manager skills in $dir" test -f "$Mgr/$dir/skills/planning-and-task-breakdown/SKILL.md"
    check "knowledge skills in $dir" test -f "$Mgr/$dir/skills/acme-knowledge-resume/SKILL.md"
    check "nested links locally excluded" git -C "$Mgr" check-ignore "$dir/skills/context-engineering"
done
check "same handoff" grep -Fq "Coordinator's Outbox" "$Mgr/CLAUDE.md"
check "owner decides" grep -Fq "Only the owner" "$Mgr/AGENTS.md"
eq "no device paths staged or visible" "" "$(git -C "$HOME/Notes" status --short)"
cp "$Mgr/AGENTS.md" "$HOME/block"
echo "existing" > "$Mgr/AGENTS.md"
check_not "custom instructions need review" "$Setup" "$Env" manager codex
eq "existing instructions preserved" existing "$(cat "$Mgr/AGENTS.md")"
cat "$HOME/block" >> "$Mgr/AGENTS.md"
check "owner-integrated entry" "$Setup" "$Env" manager codex
check "custom prefix survives" grep -q '^existing$' "$Mgr/AGENTS.md"
mkdir -p "$HOME/review"
check "place reviewer independently" env REVIEW_HOME="$HOME/review" "$Setup" "$Env" review codex
check "review skill linked" test -f "$HOME/review/.agents/skills/code-review-and-quality/SKILL.md"
check_not "keep code roles out of Manager" env REVIEW_HOME="$Mgr" "$Setup" "$Env" review codex
cat > "$HOME/vault.env" <<'VAULT'
PROJECT=Notes
SLUG=notes
WORKFLOW=notes-vault
VAULT=$HOME/Notes
VAULT
check "vault Manager uses repo root" "$Setup" "$HOME/vault.env" manager codex
check "vault role knows intake" grep -q 'intake' "$HOME/Notes/AGENTS.md"
check_not "vault Manager stays in project" env MANAGER_HOME="$HOME/elsewhere" "$Setup" "$HOME/vault.env" manager codex
check "Coordinator placement" env COORDINATOR_HOME="$HOME/review" "$Setup" "$Env" coordinator claude
check "Coordinator skill" test -f "$HOME/review/.claude/skills/context-engineering/SKILL.md"
mv "$HOME/src/Acme-Leeway" "$HOME/disconnected"
unlink "$Mgr/.agents/skills/context-engineering"
check "regenerate Manager without Leeway" "$Setup" "$Env" manager codex
check "regenerated Manager link" test -f "$Mgr/.agents/skills/context-engineering/SKILL.md"
check_not "missing skill source" env ROLE_SKILLS_SRC="$HOME/absent" "$Setup" "$Env" manager codex
for client in codex claude; do
    dir=.agents
    [ "$client" = codex ] || dir=.claude
    conflict="$Mgr/$dir/skills/acme-knowledge-resume"
    unlink "$conflict"
    mkdir -p "$conflict"
    echo local > "$conflict/SKILL.md"
    check_not "$client rejects conflicting project skill" "$Setup" "$Env" manager "$client"
    eq "$client keeps local content" local "$(cat "$conflict/SKILL.md")"
    mv "$conflict" "$HOME/saved-$client"
    check "$client recovers after owner resolves conflict" "$Setup" "$Env" manager "$client"
    check "$client uses the project's actual source" test "$conflict" -ef "$HOME/src/Acme-Knowledge/skills/acme-knowledge-resume"
done
broken="$Mgr/.agents/skills/context-engineering"
unlink "$broken"
ln -s "$HOME/missing" "$broken"
check_not "broken role link blocks activation" "$Setup" "$Env" manager codex
eq "broken link left for owner review" "$HOME/missing" "$(readlink "$broken")"
done_test
