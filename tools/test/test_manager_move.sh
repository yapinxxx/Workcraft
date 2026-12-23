. "$(dirname "$0")/lib.sh"
Setup="$Repo/core/scripts/configure-role.sh"
export ROLE_SKILLS_SRC
ROLE_SKILLS_SRC="$(fake_skills)"
for s in planning-and-task-breakdown context-engineering doubt-driven-development; do
    mkdir -p "$ROLE_SKILLS_SRC/skills/$s"
    touch "$ROLE_SKILLS_SRC/skills/$s/SKILL.md"
done
for wf in notes-vault team-forge-pr; do
    envfile="$HOME/$wf.env"
    printf '%s\n' "WORKFLOW=$wf" 'PROJECT=Sample' 'SLUG=sample' 'WORKSPACE=$HOME/src' 'VAULT=$HOME/Notes' > "$envfile"
    old="$HOME/Notes/$wf old"; new="$HOME/Notes/$wf new"
    check "$wf first activation" env MANAGER_HOME="$old" "$Setup" "$envfile" manager codex
    echo original > "$old/report.md"
    if MANAGER_HOME="$new" "$Setup" "$envfile" manager claude >"$HOME/result" 2>&1; then
        fail "$wf changed home silently"
    fi
    check "$wf reports old" grep -Fq "$old" "$HOME/result"
    check "$wf reports new" grep -Fq "$new" "$HOME/result"
    check_not "$wf no new folder" test -e "$new"
    check "$wf previous home still works" env MANAGER_HOME="$old" "$Setup" "$envfile" manager claude
    check_not "$wf incorrect confirmation" env MANAGER_HOME="$new" WORKCRAFT_CONFIRM_MANAGER_FROM=wrong "$Setup" "$envfile" manager codex
    check "$wf explicit change" env MANAGER_HOME="$new" WORKCRAFT_CONFIRM_MANAGER_FROM="$old" "$Setup" "$envfile" manager codex
    check "$wf both clients share choice" env MANAGER_HOME="$new" "$Setup" "$envfile" manager claude
    eq "$wf report retained" original "$(cat "$old/report.md")"
    check_not "$wf no duplicate report" test -e "$new/report.md"
done
done_test
