# Exercise Git's editor and noninteractive paths in a disposable checkout.
. "$(dirname "$0")/lib.sh"
R="$HOME/messages"
repo "$R" || exit 1
cd "$R" || exit 1
git config user.name tester
git config user.email tester@example.invalid
mkdir -p tools
cp "$Repo/tools/deny-path.sh" "$Repo/tools/leak-check.sh" "$Repo/tools/leak-patterns" "$Repo/tools/leak-allow" tools/
git config core.hooksPath "$Repo/tools/hooks"
git config commit.template "$Repo/tools/commit-template.txt"
git config workcraft.denyFile "$HOME/deny"
export WORKCRAFT_DENY="$HOME/deny"
echo forbidden-example > "$HOME/deny"
check "hook installed" test -x "$Repo/tools/hooks/commit-msg"
check "template available" test -s "$Repo/tools/commit-template.txt"

valid='feat(skills): retain project skills across role changes

**Why**
- Reviewers lose access to shared project knowledge when switching roles.

**How**
- Keep project links separate from role links.

**Verification**
- Checked the links before and after switching roles.'
commit_message() {
    git commit -q --allow-empty -m "$1"
}
check "structured commit" commit_message "$valid"
check "breaking change and trailer" commit_message "${valid/):/)!:}

BREAKING CHANGE: regenerate the links"
check "optional sections" commit_message "$(sed '/^\*\*How/i **Root cause**\n- The cleanup removes every link.
    /^\*\*Verification/i **Impact**\n- Project links survive a role change.' <<< "$valid")"
check_not "missing scope" commit_message "${valid/(skills)/}"
check_not "title only" commit_message "docs(guide): explain setup"
check_not "empty section" commit_message "${valid/- Keep project links separate from role links./# TODO}"
check_not "placeholder" commit_message "${valid/- Keep project links separate from role links./- TODO}"
check_not "missing verification" commit_message "${valid%\*\*Verification*}"
check_not "copied template prompt" commit_message "${valid/- Keep project links separate from role links./- What changed, and why this approach?}"
check_not "out-of-order headings" commit_message "$(sed 's/Why/Temp/;s/How/Why/;s/Temp/How/' <<< "$valid")"
check_not "duplicate heading" commit_message "$valid

**Why**
- Another reason."
check_not "unchanged template" env GIT_EDITOR=true git commit -q --allow-empty
cat > "$HOME/editor" <<'EDITOR'
#!/usr/bin/env bash
sed -i '1c docs(guide): explain workspace setup
/^\*\*Why/a - New users need a starting point.
/^\*\*How/a - Link the guide from the README.
/^\*\*Verification/a - Opened the link in a browser.' "$1"
EDITOR
check "fill template via editor" env GIT_EDITOR="bash $HOME/editor" git commit -q --allow-empty
echo change > verbose
git add verbose
check "verbose editor" env GIT_EDITOR="bash $HOME/editor" git commit -qv --allow-empty
check "autosquash" git commit -q --allow-empty --fixup HEAD
echo sample > sample
git add sample
check "ordinary file commit" commit_message "$valid"
check "generated revert" git revert --no-edit HEAD
git switch -qc side
commit_message "$valid" || fail "prepare merge"
git switch -q main
check "generated merge" git merge -q --no-ff --no-edit side
unset WORKCRAFT_DENY
check "configured deny-list supports clean commits" commit_message "$valid"
echo forbidden-example > sample
git add sample
check_not "configured deny-list still blocks leaks" commit_message "$valid"
done_test
