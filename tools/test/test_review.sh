#!/usr/bin/env bash
# Exercise the review helper against disposable local history and synthetic logs.
. "$(dirname "$0")/lib.sh"
review() { python3 -I "$Repo/tools/review.py" "$@"; }

Tmp="$(mktemp -d)" || exit 1
trap 'rm -rf "$Tmp"' EXIT
cd "$Tmp" || exit 1
printf '== test_one\n  ok    private text\npassed 1/1\n' >good
summary="$(review log good)"
eq "successful exit" 0 "$?"
eq "only the total is printed" 'passed 1/1' "$summary"
printf '== test_one\n  FAIL  private text\npassed 0/1, failed: test_one.sh\n' >bad
summary="$(review log <bad)"
eq "failure exit" 1 "$?"
eq "only the failed suite is named" 'passed 0/1, failed: test_one.sh' "$summary"
invalid() {
    local status=0
    printf '%b' "$1" | review log >/dev/null 2>&1 || status=$?
    eq "$2" 2 "$status"
}
invalid '' "empty log"
invalid '== test_one\n' "interrupted run"
invalid '== test_one\npassed 2/2\n' "wrong count"
invalid '== test_one\n  FAIL  broken\npassed 1/1\n' "contradictory success"
invalid '== test_one\npassed 0/1, failed: test_two.sh\n' "wrong failed suite"
invalid '== test_one\npassed 1/1\n== test_two\npassed 1/1\n' "multiple runs"

git init -q -b base || exit 1
git config user.name tester
git config user.email tester@example.invalid
git commit -qm start --allow-empty || exit 1
for branch in one two; do
    git checkout -qb "$branch" base || exit 1
    touch "shared file" "$branch"
    git add "shared file" "$branch"
    git commit -qm "$branch" || exit 1
done
summary="$(review branches base one two one)"
eq "comparison exit" 0 "$?"
check "count distinct paths" grep -Fx '3 distinct paths | 1 shared' <<<"$summary"
check "name both branches" grep -Fx '"shared file" | one, two' <<<"$summary"
check_not "unknown ref fails" review branches base missing
done_test
