# leak-check.sh via the pre-commit hook, on a throwaway repo with a made-up deny-list.
. "$(dirname "$0")/lib.sh"
R="$HOME/r"; repo "$R"
mkdir -p "$R/tools/hooks"
cp "$Repo/tools/deny-path.sh" "$Repo/tools/leak-check.sh" "$Repo/tools/leak-patterns" "$Repo/tools/leak-allow" "$R/tools/"; cp "$Repo/tools/hooks/pre-commit" "$Repo/tools/hooks/pre-push" "$R/tools/hooks/"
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
# An empty list adds no exemptions. A dot in a public name is literal.
export WORKCRAFT_ALLOW="$HOME/allow"
printf '# no entries\n' > "$WORKCRAFT_ALLOW"
echo zorbcorp > "$R/blocked.md"; check_not "comments alone grant nothing" commit; undo
printf 'zorbcorp.tools' > "$WORKCRAFT_ALLOW"
echo zorbcorpXtools > "$R/blocked.md"; check_not "a literal dot cannot match X" commit; undo
echo zorbcorp.tools > "$R/literal.md"; check "literal name without final newline passes" commit
git -C "$R" rm -q literal.md && git -C "$R" commit -qm "remove literal fixture"
# Allow-list for deny hits: frees only the exact phrase, case-insensitive, also in file names.
export WORKCRAFT_ALLOW="$HOME/allow"
printf '# public\nzorbcorp/tools\nzorbcorp.tools\n' > "$WORKCRAFT_ALLOW"
echo "see zorbcorp/tools" > "$R/k.md";            check     "allowed phrase passes" commit
echo "see ZorbCorp/Tools" > "$R/l.md";            check     "allowed phrase passes in any case" commit
echo "zorbcorp/tools and zorbcorp" > "$R/m.md";   check_not "denied word next to an allowed phrase blocked" commit; undo
echo "zorbcorp" > "$R/n.md";                      check_not "allow-list does not free the word itself" commit; undo
echo x > "$R/zorbcorp-tools.md";                  check_not "file name not on the allow-list blocked" commit; undo
printf 'zorbcorp/tools\nzorbcorp-tools\nzorbcorp.tools\n' > "$WORKCRAFT_ALLOW"
echo x > "$R/zorbcorp-tools.md";                  check     "allowed phrase in a file name passes" commit
check     "--all honours the allow-list" bash -c "cd '$R' && tools/leak-check.sh --all"
check "--history accepts only listed phrases" bash -c "cd '$R' && tools/leak-check.sh --history"
git -C "$R" rm -q k.md l.md zorbcorp-tools.md && git -C "$R" commit -qm "remove allow cases"
unset WORKCRAFT_ALLOW

# Built-in patterns, whatever the deny-list says.
# Values are assembled at runtime so this file itself passes the leak check.
D=.; At=@; Hm=/home
echo "db at 192${D}168${D}3${D}7" > "$R/f.md";    check_not "private IP blocked" commit; undo
echo "see build-1${D}team${D}corp" > "$R/g.md";   check_not "internal host blocked" commit; undo
echo "ask jane${D}doe${At}bigco${D}com" > "$R/h.md"; check_not "real e-mail blocked" commit; undo
echo "logs in $Hm/jdoe/x" > "$R/i.md";            check_not "home path with a user name blocked" commit; undo
echo "a@example.com b@x.invalid /home/me .envrc.local 1.2.3.4" > "$R/j.md"
check "made-up examples and public IPs pass" commit
echo "zorbcorp" > "$R/e.md"; git -C "$R" add e.md; git -C "$R" commit -qm x --no-verify
check_not "--all finds a committed leak" bash -c "cd '$R' && tools/leak-check.sh --all"

# --history and the pre-push gate (the leak above was committed with --no-verify, then removed).
git -C "$R" rm -q e.md && git -C "$R" commit -qm "remove e"
check     "--all is clean after removal" bash -c "cd '$R' && tools/leak-check.sh --all"
check_not "--history still finds the removed leak" bash -c "cd '$R' && tools/leak-check.sh --history"
git init -q --bare "$HOME/remote.git"; git -C "$R" remote add origin "$HOME/remote.git"
check_not "push blocked without the policy mark" git -C "$R" push -q origin main
git -C "$R" config workcraft.policy-checked 2026-01-01
check_not "push blocked while history has a leak" git -C "$R" push -q origin main
C="$HOME/clean"; repo "$C"; mkdir -p "$C/tools/hooks"
cp "$R/tools/deny-path.sh" "$R/tools/leak-check.sh" "$R/tools/leak-patterns" "$R/tools/leak-allow" "$C/tools/"; cp "$R"/tools/hooks/* "$C/tools/hooks/"
git -C "$C" config core.hooksPath tools/hooks; git -C "$C" config user.name tester; git -C "$C" config user.email tester@example.invalid
git -C "$C" add -A && git -C "$C" commit -qm tools; git -C "$C" config workcraft.policy-checked 2026-01-01
git init -q --bare "$HOME/remote2.git"; git -C "$C" remote add origin "$HOME/remote2.git"
check     "clean history with the mark pushes" git -C "$C" push -q origin main
done_test
