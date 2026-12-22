#!/usr/bin/env bash
# Block private names from entering this repo.
#
# Usage: tools/leak-check.sh [--staged | --all | --history]
#   --staged  (default; the pre-commit hook) checks the lines and file names being committed,
#             and the author/committer identity.
#   --all     checks every tracked file and the identity.
#   --history (the pre-push hook) checks every line and file name ever added in any commit,
#             every commit message, author and committer, and every tag message.
#
# Deny-list: $WORKCRAFT_DENY (default ~/.config/workcraft/deny-words), OUTSIDE this repo
# because the list itself names what must not appear. One extended regex per line,
# case-insensitive; '#' starts a comment. Example lines:
#   acme-corp
#   @acme\.com
#   \bproject-x\b
# Missing list = failure: an unchecked commit is not a safe commit.
#
# Allow-list for deny hits: $WORKCRAFT_ALLOW (default ~/.config/workcraft/allow-words), also
# private, for names you know are public (e.g. this repo's own name, your forge account).
# One literal phrase per line, case-insensitive. Each allowed phrase is masked with a space
# before the deny-list is checked, so an entry frees exactly what it names: allowing
# `acme/tools` lets "acme/tools" through but still blocks a lone "acme". Missing = no exemptions.
#
# Also checks tools/leak-patterns (built-in, generic: private IPs, internal hosts, e-mail
# addresses, home paths), with exemptions for made-up example values in tools/leak-allow.

set -euo pipefail
Mode="${1:---staged}"
Here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ConfiguredDeny="$(git config --path --get workcraft.denyFile || true)"
Deny="${WORKCRAFT_DENY:-${ConfiguredDeny:-$HOME/.config/workcraft/deny-words}}"
cd "$(git rev-parse --show-toplevel)"

if [ ! -r "$Deny" ]; then
    echo "leak-check: no deny-list at $Deny" >&2
    echo "  create it (one regex per line, see tools/leak-check.sh), or set WORKCRAFT_DENY" >&2
    exit 1
fi
Patterns="$(mktemp)"
grep -Ev '^[[:space:]]*(#|$)' "$Deny" > "$Patterns" || true
# Escape literal names before building substitutions. A space preserves word boundaries.
AllowDeny="${WORKCRAFT_ALLOW:-$HOME/.config/workcraft/allow-words}"
Strip="$(mktemp)"
if [ -f "$AllowDeny" ]; then
    sed -E '/^[[:space:]]*(#|$)/d; s/[][\\.^$*+?(){}|]/\\&/g' "$AllowDeny" |
    while IFS= read -r phrase || [ -n "$phrase" ]; do
        if [[ "$phrase" == *$'\x01'* ]]; then
            echo "leak-check: invalid control character in allow-list" >&2
            exit 1
        fi
        printf 's\x01%s\x01 \x01gI\n' "$phrase"
    done > "$Strip"
    sed -E -f "$Strip" </dev/null
fi
strip() { if [ -s "$Strip" ]; then sed -E -f "$Strip"; else cat; fi; }
denied() { strip | grep -Eiqf "$Patterns"; }   # stdin: text; true when a denied word is left
if [ ! -s "$Patterns" ]; then
    echo "leak-check: deny-list $Deny has no patterns" >&2
    exit 1
fi

Found=0
report() { echo "leak-check: $1" >&2; Found=1; }

# Built-in patterns: print hits (prefix:match) that no exemption covers.
Builtin="$(mktemp)"; Allow="$(mktemp)"; trap 'rm -f "$Patterns" "$Strip" "$Builtin" "$Allow"' EXIT
grep -Ev '^[[:space:]]*(#|$)' "$Here/leak-patterns" > "$Builtin" 2>/dev/null || true
grep -Ev '^[[:space:]]*(#|$)' "$Here/leak-allow" > "$Allow" 2>/dev/null || true
builtin_hits() {  # stdin: "<where>:<match>" lines
    while IFS= read -r h; do
        m="${h##*:}"
        if [ -s "$Allow" ] && grep -Eiqf "$Allow" <<<"$m"; then continue; fi
        echo "$h"
    done
}

# Identity: author and committer of the commit being made.
for who in GIT_AUTHOR_IDENT GIT_COMMITTER_IDENT; do
    Ident="$(git var "$who" 2>/dev/null | sed 's/ [0-9]* [-+][0-9]*$//')"
    if denied <<<"$Ident"; then
        report "$who matches the deny-list: $Ident (set user.name/user.email for this repo)"
    fi
done

case "$Mode" in
    --staged)
        # File names being added or renamed.
        while IFS= read -r f; do
            denied <<<"$f" && report "file name: $f"
        done < <(git diff --cached --name-only --diff-filter=ACR)
        # Added lines, with their file.
        Hits="$(git diff --cached -U0 --no-color --diff-filter=ACM \
            | awk '/^\+\+\+ /{f=substr($0,7); next} /^\+/ && !/^\+\+\+/{print f": "substr($0,2)}' \
            | strip | grep -Eif "$Patterns" || true)"
        [ -n "$Hits" ] && report "added lines:"$'\n'"$Hits"
        if [ -s "$Builtin" ]; then
            Hits="$(git diff --cached -U0 --no-color --diff-filter=ACM \
                | awk '/^\+\+\+ /{f=substr($0,7); next} /^\+/ && !/^\+\+\+/{print f": "substr($0,2)}' \
                | while IFS= read -r l; do { grep -Eoi -f "$Builtin" <<<"$l" || true; } | sed "s|^|${l%%: *}:|"; done \
                | builtin_hits)"
            [ -n "$Hits" ] && report "built-in patterns (private IP, internal host, e-mail, home path):"$'\n'"$Hits"
        fi
        ;;
    --all)
        while IFS= read -r f; do
            denied <<<"$f" && report "file name: $f"
        done < <(git ls-files)
        Hits="$(git grep -n -I -i -E -f "$Patterns" | strip | grep -Eif "$Patterns" || true)"
        [ -n "$Hits" ] && report "tracked files:"$'\n'"$Hits"
        if [ -s "$Builtin" ]; then
            Hits="$(git grep -n -o -I -i -E -f "$Builtin" | builtin_hits || true)"
            [ -n "$Hits" ] && report "built-in patterns (private IP, internal host, e-mail, home path):"$'\n'"$Hits"
        fi
        ;;
    --history)
        Names="$(git log --all --name-only --format= | sort -u)"
        while IFS= read -r f; do
            [ -n "$f" ] && denied <<<"$f" && report "file name in history: $f"
        done <<<"$Names"
        Added="$(git log --all -p --no-color --format='commit %h' \
            | awk '/^commit /{c=$2; next} /^\+\+\+ /{f=substr($0,7); next} /^\+/{print c" "f": "substr($0,2)}')"
        Hits="$(strip <<<"$Added" | grep -Eif "$Patterns" || true)"
        [ -n "$Hits" ] && report "lines added in history:"$'\n'"$Hits"
        Meta="$(git log --all --format='%h %an <%ae> %cn <%ce>'; git log --all --format='%h %s %b' | tr '\n' ' '; echo
                git for-each-ref refs/tags --format='%(refname:short) %(contents)')"
        Hits="$(strip <<<"$Meta" | grep -Eif "$Patterns" || true)"
        [ -n "$Hits" ] && report "commit messages, identities or tags:"$'\n'"$Hits"
        if [ -s "$Builtin" ]; then
            Text="$Added"$'\n'"$(git log --all --format='%h: %s %b'; git for-each-ref refs/tags --format='%(refname:short): %(contents)')"
            Hits="$(while IFS= read -r l; do { grep -Eoi -f "$Builtin" <<<"$l" || true; } | sed "s|^|${l%%: *}:|"; done <<<"$Text" | builtin_hits)"
            [ -n "$Hits" ] && report "built-in patterns in history (private IP, internal host, e-mail, home path):"$'\n'"$Hits"
        fi
        ;;
    *)
        echo "Usage: $0 [--staged | --all | --history]" >&2; exit 2 ;;
esac

if [ $Found -ne 0 ]; then
    echo "leak-check: blocked. Rewrite in general terms (see core/skills/workflow-feedback, Harvest)." >&2
    exit 1
fi
echo "leak-check: clean ($Mode)"
