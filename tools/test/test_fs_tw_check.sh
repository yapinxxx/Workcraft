# fs-tw-check.sh flags Mandarin-only words outside code, and the shipped fs-TW docs are clean.
. "$(dirname "$0")/lib.sh"
FC="$Repo/tools/fs-tw-check.sh"
printf '# 標題\n\n這馬猶未做。\n\n`這個 in code`\n\n```\n我們 in a block\n```\n' > "$HOME/ok.md"
check "Taigi text and code are clean" bash "$FC" "$HOME/ok.md"
printf '我們現在還沒做。\n' > "$HOME/bad.md"
check_not "Mandarin words flagged" bash "$FC" "$HOME/bad.md"
eq "each word reported" 3 "$(bash "$FC" "$HOME/bad.md" 2>/dev/null | wc -l)"
for f in $(cd "$Repo" && git ls-files '*.fs-TW.md' '*.fs-TW.svg'; ls "$Repo"/docs/*.fs-TW.md 2>/dev/null | sed "s|$Repo/||"); do
    check "$f is clean" bash "$FC" "$Repo/$f"
done
done_test
