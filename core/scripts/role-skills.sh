#!/usr/bin/env bash
# Link one role's skills into a worktree, kept out of the product repo.
#
# Usage: role-skills.sh <worktree> <role>
#
# - Roles and their skills come from role-skills.conf: the worktree's workspace copy
#   (<workspace>/role-skills.conf) if present, else $ROLE_SKILLS_CONF, else the team-forge-pr one.
# - Skills are linked from $ROLE_SKILLS_SRC/skills (default ~/github-project/agent-skills).
# - Removes links left by a previous role first (only symlinks into $ROLE_SKILLS_SRC; real
#   skills tracked by the repo are never touched).
# - Ignores each link by name in the repo's shared .git/info/exclude, so nothing shows up in
#   git status. A plain folder (the Manager's) gets links only.
# - Role `none` removes the links.

set -euo pipefail
Here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
Src="${ROLE_SKILLS_SRC:-$HOME/github-project/agent-skills}"

if [ $# -ne 2 ]; then
    echo "Usage: $0 <worktree> <role>" >&2
    exit 1
fi
Wt="$(cd "$1" && pwd)"
Role="$2"

Conf="$(dirname "$Wt")/role-skills.conf"
[ -f "$Conf" ] || Conf="$(dirname "$(dirname "$Wt")")/role-skills.conf"
[ -f "$Conf" ] || Conf="${ROLE_SKILLS_CONF:-$Here/../../workflows/team-forge-pr/role-skills.conf}"

Line="$(grep -E "^$Role( |$)" "$Conf" || true)"
if [ -z "$Line" ]; then
    echo "Unknown role: $Role (roles in $Conf: $(grep -Ev '^(#|$)' "$Conf" | awk '{print $1}' | tr '\n' ' '))" >&2
    exit 1
fi
read -r _ Skills <<<"$Line"

InGit=yes
git -C "$Wt" rev-parse --show-toplevel >/dev/null 2>&1 || InGit=no
if [ $InGit = yes ]; then
    Exclude="$(git -C "$Wt" rev-parse --path-format=absolute --git-common-dir)/info/exclude"
    mkdir -p "$(dirname "$Exclude")"; touch "$Exclude"
    add_exclude() { grep -qxF "$1" "$Exclude" || echo "$1" >> "$Exclude"; }
else
    add_exclude() { :; }
fi

mkdir -p "$Wt/.claude/skills"
find "$Wt/.claude/skills" -maxdepth 1 -type l -lname "$Src/*" -print -delete | sed 's|^|removed |'

for s in $Skills; do
    if [ ! -d "$Src/skills/$s" ]; then
        echo "missing $s (not in $Src/skills)" >&2
        exit 1
    fi
    if [ -e "$Wt/.claude/skills/$s" ] && [ ! -L "$Wt/.claude/skills/$s" ]; then
        echo "skip    $s (a real skill with this name already exists here)" >&2
        continue
    fi
    ln -sfn "$Src/skills/$s" "$Wt/.claude/skills/$s"
    add_exclude "/.claude/skills/$s"    # no trailing slash: a symlink is not a directory to git
    echo "linked  $s"
done

# Some skills read shared checklists at ../../references/*.md
if [ -n "$Skills" ] && [ -d "$Src/references" ]; then
    ln -sfn "$Src/references" "$Wt/.claude/references"
    add_exclude "/.claude/references"
elif [ -L "$Wt/.claude/references" ]; then
    rm "$Wt/.claude/references"
fi

# Should print nothing: the links must never appear as changes.
if [ $InGit = yes ]; then git -C "$Wt" status --short -- .claude; fi
exit 0
