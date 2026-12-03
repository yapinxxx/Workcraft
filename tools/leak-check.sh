#!/usr/bin/env bash
# Block private names from entering this repo.
#
# Usage: tools/leak-check.sh [--staged | --all]
#   --staged (default; the pre-commit hook) checks the lines and file names being committed,
#            and the author/committer identity.
#   --all    checks every tracked file and the identity.
#
# Deny-list: $WORKCRAFT_DENY (default ~/.config/workcraft/deny-words), OUTSIDE this repo
# because the list itself names what must not appear. One extended regex per line,
# case-insensitive; '#' starts a comment. Example lines:
#   acme-corp
#   @acme\.com
#   \bproject-x\b
# Missing list = failure: an unchecked commit is not a safe commit.

set -euo pipefail
Mode="${1:---staged}"
Deny="${WORKCRAFT_DENY:-$HOME/.config/workcraft/deny-words}"
cd "$(git rev-parse --show-toplevel)"

if [ ! -r "$Deny" ]; then
    echo "leak-check: no deny-list at $Deny" >&2
    echo "  create it (one regex per line, see tools/leak-check.sh), or set WORKCRAFT_DENY" >&2
    exit 1
fi
Patterns="$(mktemp)"; trap 'rm -f "$Patterns"' EXIT
grep -Ev '^[[:space:]]*(#|$)' "$Deny" > "$Patterns" || true
if [ ! -s "$Patterns" ]; then
    echo "leak-check: deny-list $Deny has no patterns" >&2
    exit 1
fi

Found=0
report() { echo "leak-check: $1" >&2; Found=1; }

# Identity: author and committer of the commit being made.
for who in GIT_AUTHOR_IDENT GIT_COMMITTER_IDENT; do
    Ident="$(git var "$who" 2>/dev/null | sed 's/ [0-9]* [-+][0-9]*$//')"
    if grep -Eiqf "$Patterns" <<<"$Ident"; then
        report "$who matches the deny-list: $Ident (set user.name/user.email for this repo)"
    fi
done

case "$Mode" in
    --staged)
        # File names being added or renamed.
        while IFS= read -r f; do
            grep -Eiqf "$Patterns" <<<"$f" && report "file name: $f"
        done < <(git diff --cached --name-only --diff-filter=ACR)
        # Added lines, with their file.
        Hits="$(git diff --cached -U0 --no-color --diff-filter=ACM \
            | awk '/^\+\+\+ /{f=substr($0,7); next} /^\+/ && !/^\+\+\+/{print f": "substr($0,2)}' \
            | grep -Eif "$Patterns" || true)"
        [ -n "$Hits" ] && report "added lines:"$'\n'"$Hits"
        ;;
    --all)
        while IFS= read -r f; do
            grep -Eiqf "$Patterns" <<<"$f" && report "file name: $f"
        done < <(git ls-files)
        Hits="$(git grep -n -I -i -E -f "$Patterns" || true)"
        [ -n "$Hits" ] && report "tracked files:"$'\n'"$Hits"
        ;;
    *)
        echo "Usage: $0 [--staged | --all]" >&2; exit 2 ;;
esac

if [ $Found -ne 0 ]; then
    echo "leak-check: blocked. Rewrite in general terms (see core/skills/workflow-feedback, Harvest)." >&2
    exit 1
fi
echo "leak-check: clean ($Mode)"
