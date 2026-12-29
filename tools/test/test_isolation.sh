# A test started without run.sh is refused before it can touch the caller's home.
. "$(dirname "$0")/lib.sh"
Real="$HOME/real home"; Deny="$Real/.config/workcraft/deny-words"
mkdir -p "$Real/src" "$(dirname "$Deny")"
echo mine > "$Real/src/keep"; echo private-name > "$Deny"
snapshot() { (cd "$Real" && find . -type f -exec cksum {} + | sort; find . -type d | sort); }
Before="$(snapshot)"

# test_new_project.sh removes ~/src and the default deny-list.
Out="$(env -u WORKCRAFT_DENY HOME="$Real" bash "$Repo/tools/test/test_new_project.sh" 2>&1)"; Rc=$?
eq    "direct run refused" 2 "$Rc"
check "refusal names run.sh" grep -q 'tools/test/run.sh test_new_project' <<<"$Out"
eq    "home unchanged" "$Before" "$(snapshot)"

for t in "$Repo"/tools/test/test_*.sh; do
    eq "$(basename "$t") loads the guard first" '. "$(dirname "$0")/lib.sh"' "$(grep -vEm1 '^(#|$)' "$t")"
done
done_test
