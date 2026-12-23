# role-skills.sh: links a role's skills, switches roles cleanly, keeps git status clean.
. "$(dirname "$0")/lib.sh"
RS="$Repo/core/scripts/role-skills.sh"
export ROLE_SKILLS_SRC; ROLE_SKILLS_SRC="$(fake_skills)"

Ws="$HOME/ws"; Wt="$Ws/App"; repo "$Wt"
cp "$Repo/workflows/solo-fork/role-skills.conf" "$Ws/role-skills.conf"

check "review role links" bash "$RS" "$Wt" review
check "review skill linked" test -L "$Wt/.claude/skills/code-review-and-quality"
eq    "git status stays clean" "" "$(git -C "$Wt" status --short)"
check "switch to fix" bash "$RS" "$Wt" fix
check_not "old role's skill removed" test -e "$Wt/.claude/skills/code-review-and-quality"
check "fix skill linked" test -L "$Wt/.claude/skills/debugging-and-error-recovery"

# A real skill tracked in the repo is never touched.
mkdir -p "$Wt/.claude/skills/team-skill" && echo team > "$Wt/.claude/skills/team-skill/SKILL.md"
check "role none" bash "$RS" "$Wt" none
eq    "none removes only links" "team-skill" "$(ls "$Wt/.claude/skills")"

check_not "solo-fork excludes the Manager role" bash "$RS" "$Wt" manager
check_not "unknown role refused" bash "$RS" "$Wt" nope

# Without a workspace conf, the team-forge-pr mapping applies.
Lone="$HOME/lone/r"; repo "$Lone"
check_not "default team mapping excludes Manager" bash "$RS" "$Lone" manager
check "fallback conf has pr role" bash "$RS" "$Lone" pr

# A plain folder (no git) gets links only.
mkdir -p "$Ws/Manager"
check "plain folder works" bash "$RS" "$Ws/Manager" review

# Codex in a linked worktree uses its own skill directory and the common Git exclude file.
CodexWt="$Ws/codex"
Knowledge="$HOME/knowledge"
mkdir -p "$Knowledge/skills/acme-knowledge-resume"
echo resume > "$Knowledge/skills/acme-knowledge-resume/SKILL.md"
git -C "$Wt" worktree add --detach "$CodexWt"
check "Codex role and knowledge skills link" bash "$RS" "$CodexWt" review codex "$Knowledge"
check "Codex role skill linked" test -L "$CodexWt/.agents/skills/code-review-and-quality"
check "Codex project skill linked" test -L "$CodexWt/.agents/skills/acme-knowledge-resume"
check_not "Codex does not create Claude settings" test -e "$CodexWt/.claude"
eq "Codex worktree stays clean" "" "$(git -C "$CodexWt" status --short)"
check "Codex can switch roles" bash "$RS" "$CodexWt" fix codex "$Knowledge"
check_not "Codex removes previous role skill" test -L "$CodexWt/.agents/skills/code-review-and-quality"
check "Codex project skill survives role switch" test -L "$CodexWt/.agents/skills/acme-knowledge-resume"
check_not "unsupported agent refused" bash "$RS" "$CodexWt" review other
done_test
