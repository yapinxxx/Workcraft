# leak-check.sh via the pre-commit hook, on a throwaway repo with a made-up deny-list.
. "$(dirname "$0")/lib.sh"
R="$HOME/r"; repo "$R"
mkdir -p "$R/tools/hooks"
cp "$Repo/tools/leak-check.sh" "$R/tools/"; cp "$Repo/tools/hooks/pre-commit" "$R/tools/hooks/"
git -C "$R" config core.hooksPath tools/hooks
git -C "$R" config user.name tester; git -C "$R" config user.email tester@example.invalid
export WORKCRAFT_DENY="$HOME/deny"
printf '# test list\nzorbcorp\n@zorb\\.example\n\\bprojx\\b\n' > "$WORKCRAFT_DENY"
commit() { git -C "$R" add -A && git -C "$R" commit -qm test; }
undo()   { git -C "$R" reset -q --hard HEAD; git -C "$R" clean -qfd; }

echo ok > "$R/ok.md";              check     "clean commit passes" commit
echo "see zorbcorp" > "$R/a.md";   check_not "denied word in content blocked" commit; undo
echo x > "$R/ZorbCorp-notes.md";   check_not "denied word in file name blocked (any case)" commit; undo
echo y > "$R/b.md"; git -C "$R" add -A
check_not "denied identity blocked" git -C "$R" -c user.email=me@zorb.example commit -qm x; undo
echo "projxy and subprojx" > "$R/c.md"; check "word boundary: no false positive" commit
echo z > "$R/d.md"
check_not "missing deny-list blocks" env WORKCRAFT_DENY="$HOME/none" bash -c "cd '$R' && git add -A && git commit -qm x"; undo
printf '# only comments\n' > "$HOME/empty"
check_not "empty deny-list blocks" env WORKCRAFT_DENY="$HOME/empty" bash "$R/tools/leak-check.sh" --all
echo "zorbcorp" > "$R/e.md"; git -C "$R" add e.md; git -C "$R" commit -qm x --no-verify
check_not "--all finds a committed leak" bash -c "cd '$R' && tools/leak-check.sh --all"
done_test
