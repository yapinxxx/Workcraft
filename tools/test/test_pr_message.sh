# Exercise local Markdown drafts and the JSON input adapter.
. "$(dirname "$0")/lib.sh"
cd "$Repo" || exit 1

validate() {
    python3 -I tools/check-commit-message.py --pr <<< "$1"
}
title='feat(skills): keep shared skills available during role changes'
body='**Why**\n- Reviewers need shared knowledge.\n\n**How**\n- Separate role links from project links.\n\n**Verification**\n- Checked the links after switching roles.'
payload() {
    printf '{"title":"%s","body":"%s"}' "$1" "$2"
}
valid="$(payload "$title" "$body")"
check "local PR with required sections" validate "$valid"
check "GitHub event" validate "{\"pull_request\":$valid}"
check "CRLF input" validate "$(payload "$title" "${body//\\n/\\r\\n}")"
check "optional impact" validate "$(payload "$title" "${body/\*\*Verification\*\*/**Impact**\\n- Shared links persist.\\n\\n**Verification**}")"
check_not "missing body" validate "{\"title\":\"$title\",\"body\":null}"
check_not "missing scope" validate "$(payload "feat: link skills" "$body")"
check_not "autosquash title" validate "$(payload "fixup! $title" "$body")"
check_not "revert exception" validate '{"title":"Revert \"change\"","body":"This reverts commit abc."}'
check_not "missing verification" validate "$(payload "$title" "${body%\*\*Verification*}")"
check_not "hidden placeholder" validate "$(payload "$title" "${body/Reviewers need shared knowledge./<!-- explain -->}")"
check_not "invalid JSON" validate "not JSON"
check_not "missing event fields" validate '{"pull_request":{}}'
check "template exists" test -s .github/pull_request_template.md
template="$(python3 -I -c 'import json, sys; print(json.dumps(dict(title=sys.argv[1], body=sys.stdin.read())))' "$title" < .github/pull_request_template.md)"
check_not "unfilled template" validate "$template"
# A draft is also the exact text of the proposed squash commit.
draft="$HOME/pr draft.md"
check_draft() {
    python3 -I tools/check-commit-message.py --pr-file "$draft"
}
printf '%s\n\n%b\n' "$title" "$body" > "$draft"
check "validate offline draft with a space in its path" check_draft
check "same draft passes the commit hook" tools/hooks/commit-msg "$draft"
printf '%s\n%b\n' "$title" "$body" > "$draft"
check_not "missing separator" check_draft
printf '%s\n\n' "$title" > "$draft"
cat .github/pull_request_template.md >> "$draft"
check_not "unfinished local draft" check_draft
printf 'fixup! %s\n\n%b\n' "$title" "$body" > "$draft"
check_not "local draft cannot use a fixup title" check_draft
done_test
