. "$(dirname "$0")/lib.sh"
unset WORKCRAFT_DENY
R="$HOME/source"; repo "$R"
cp -R "$Repo"/{core,projects,workflows,tools} "$R/"
git -C "$R" config user.name tester
git -C "$R" config user.email tester@example.invalid
envfile="$(example_env team-forge-pr)"
custom="$HOME/private dir/list"
git -C "$R" config workcraft.denyFile "../private dir/list"
cd "$HOME" || exit 1
check "setup from outside Workcraft" bash "$R/core/scripts/new-project.sh" "$envfile"
check "configured list received identifiers" grep -qi acme "$custom"
check_not "default list untouched" test -e "$HOME/.config/workcraft/deny-words"
cd "$R" || exit 1
echo safe > staged.txt
git add staged.txt
check "clean file passes" bash tools/leak-check.sh --staged
echo Acme > staged.txt
git add staged.txt
check_not "new identifier blocked from same list" bash tools/leak-check.sh --staged
export WORKCRAFT_DENY="$HOME/override"
check "setup accepts override" bash core/scripts/new-project.sh "$envfile"
check "environment wins over Git" grep -qi acme "$WORKCRAFT_DENY"
echo unrelated > "$custom"
check_not "scanner uses override" bash tools/leak-check.sh --staged
check_not "refuse in-repo private list" env WORKCRAFT_DENY="$R/list" bash tools/deny-path.sh
done_test
