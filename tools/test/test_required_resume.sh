# Only the generated project resume skill is mandatory when Knowledge is configured.
. "$(dirname "$0")/lib.sh"
Env="$(example_env team-forge-pr)"
Setup="$Repo/core/scripts/configure-role.sh"
export ROLE_SKILLS_SRC
ROLE_SKILLS_SRC="$(fake_skills)"
check "bootstrap" bash "$Repo/core/scripts/new-project.sh" "$Env"
Skills="$HOME/src/Acme-Knowledge/skills"
Resume="$Skills/acme-knowledge-resume/SKILL.md"
Review="$HOME/reviewer"
mkdir -p "$Review"
mv "$Skills/acme-workflow-feedback" "$HOME/optional"
for client in codex claude; do
    mv "$Resume" "$HOME/manifest"
    if "$Setup" "$Env" review "$client" "$Review" >"$HOME/result" 2>&1; then
        fail "$client accepted missing resume"
    fi
    check "$client identifies missing manifest" grep -Fq "$Resume" "$HOME/result"
    check_not "$client does not claim success" grep -q 'start review' "$HOME/result"
    mv "$HOME/manifest" "$Resume"
    check "$client accepts repair without optional skill" "$Setup" "$Env" review "$client" "$Review"
done
done_test
