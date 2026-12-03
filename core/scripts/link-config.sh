#!/usr/bin/env bash
# Symlink a folder of personal config (laid out as in a worktree root) into a worktree.
#
# Usage: link-config.sh <config-dir> <worktree>
#
# For each file under <config-dir>:
#   - already our symlink   -> left alone
#   - tracked by git there  -> skipped (a symlink would show up as a change)
#   - identical copy        -> replaced by the symlink
#   - different copy        -> moved to <file>.bak, then linked
#   - missing               -> linked
# Afterwards runs `direnv allow` if an .envrc was linked.

set -euo pipefail

if [ $# -ne 2 ]; then
    echo "Usage: $0 <config-dir> <worktree>" >&2
    exit 1
fi
Src="$(cd "$1" && pwd)"
Wt="$(cd "$2" && pwd)"
git -C "$Wt" rev-parse --show-toplevel >/dev/null

cd "$Src"
find . -type f -printf '%P\n' | sort | while read -r Rel; do
    Target="$Wt/$Rel"
    if [ -L "$Target" ] && [ "$(readlink "$Target")" = "$Src/$Rel" ]; then
        echo "ok      $Rel"; continue
    fi
    if git -C "$Wt" ls-files --error-unmatch "$Rel" >/dev/null 2>&1; then
        echo "skip    $Rel (tracked by git in this worktree)"; continue
    fi
    mkdir -p "$(dirname "$Target")"
    if [ -e "$Target" ] || [ -L "$Target" ]; then
        if cmp -s "$Target" "$Src/$Rel"; then
            rm "$Target"
        else
            mv "$Target" "$Target.bak"; echo "backup  $Rel -> $Rel.bak"
        fi
    fi
    ln -s "$Src/$Rel" "$Target"
    echo "linked  $Rel"
done

if [ -L "$Wt/.envrc" ] && command -v direnv >/dev/null; then
    direnv allow "$Wt"
fi
