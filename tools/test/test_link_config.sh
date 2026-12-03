# link-config.sh: links personal config, backs up different copies, skips tracked files.
. "$(dirname "$0")/lib.sh"
LC="$Repo/core/scripts/link-config.sh"

Cfg="$HOME/config"; mkdir -p "$Cfg/.vscode"
echo a > "$Cfg/.envrc.local"; echo b > "$Cfg/.vscode/launch.json"; echo c > "$Cfg/tracked.txt"
Wt="$HOME/wt"; repo "$Wt"
echo old > "$Wt/.envrc.local"
echo c > "$Wt/tracked.txt"; git -C "$Wt" add tracked.txt
git -C "$Wt" -c user.name=t -c user.email=t@example.invalid commit -qm tracked

Out="$(bash "$LC" "$Cfg" "$Wt")"
eq    "new file linked" "$Cfg/.vscode/launch.json" "$(readlink "$Wt/.vscode/launch.json")"
eq    "different copy backed up" "old" "$(cat "$Wt/.envrc.local.bak")"
eq    "then linked" "$Cfg/.envrc.local" "$(readlink "$Wt/.envrc.local")"
check "tracked file skipped" grep -q '^skip .*tracked.txt' <<<"$Out"
check_not "tracked file not linked" test -L "$Wt/tracked.txt"
eq    "rerun is all ok/skip" "" "$(bash "$LC" "$Cfg" "$Wt" | grep -Ev '^(ok|skip) ')"
done_test
