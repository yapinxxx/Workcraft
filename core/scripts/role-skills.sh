#!/usr/bin/env bash
# Link one role's skills into a worktree, kept out of the product repo.
#
# Usage: role-skills.sh <worktree> <role> [claude|codex] [<knowledge-repo>]
#
# - Roles and their skills come from role-skills.conf: the worktree's workspace copy
#   (<workspace>/role-skills.conf) if present, else $ROLE_SKILLS_CONF, else the team-forge-pr one.
# - Skills are linked from $ROLE_SKILLS_SRC/skills (default ~/github-project/agent-skills).
# - Removes links left by a previous role first (only symlinks into $ROLE_SKILLS_SRC; real
#   skills tracked by the repo are never touched).
# - Ignores each link by name in the repo's shared .git/info/exclude, so nothing shows up in
#   git status. A plain folder gets links only.
# - Role `none` removes the role links. Optional project skills are shared across roles.

set -euo pipefail
Here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
Src="${ROLE_SKILLS_SRC:-$HOME/github-project/agent-skills}"

if [ $# -lt 2 ] || [ $# -gt 4 ]; then
    echo "Usage: $0 <worktree> <role> [claude|codex] [<knowledge-repo>]" >&2
    exit 1
fi
Wt="$(cd "$1" && pwd)"
Role="$2"
AgentDir="$(awk -v client="${3:-claude}" '$1 == client && $1 !~ /^#/ {print $3; exit}' "$Here/../agents/clients.conf")"
if [ -z "$AgentDir" ]; then echo "Unknown agent: $3" >&2; exit 1; fi
Knowledge=""
if [ $# -eq 4 ]; then
    Knowledge="$(cd "$4" && pwd -P)/skills"
    if [ ! -d "$Knowledge" ]; then
        echo "Missing project skills directory: $Knowledge" >&2
        exit 1
    fi
fi

Conf="$(dirname "$Wt")/role-skills.conf"
[ -f "$Conf" ] || Conf="$(dirname "$(dirname "$Wt")")/role-skills.conf"
[ -f "$Conf" ] || Conf="${ROLE_SKILLS_CONF:-$Here/../../workflows/team-forge-pr/role-skills.conf}"

Conf="${WORKCRAFT_ROLE_MAP:-$Conf}"
Line="$(awk -v role="$Role" '$1 == role && $1 !~ /^#/ { print; exit }' "$Conf")"
if [ -z "$Line" ]; then
    echo "Unknown role: $Role (roles in $Conf: $(grep -Ev '^(#|$)' "$Conf" | awk '{print $1}' | tr '\n' ' '))" >&2
    exit 1
fi
read -r _ Skills <<<"$Line"
for s in $Skills; do
    if [ ! -f "$Src/skills/$s/SKILL.md" ]; then
        echo "missing $s (not in $Src/skills)" >&2
        exit 1
    fi
done

InGit=yes
git -C "$Wt" rev-parse --show-toplevel >/dev/null 2>&1 || InGit=no
if [ $InGit = yes ]; then
    Prefix="$(git -C "$Wt" rev-parse --show-prefix)"
    Exclude="$(git -C "$Wt" rev-parse --path-format=absolute --git-common-dir)/info/exclude"
    mkdir -p "$(dirname "$Exclude")"; touch "$Exclude"
    add_exclude() {
        local path="/$Prefix${1#/}"
        path="$(sed 's/[][?*\\]/\\&/g' <<<"$path")"
        grep -qxF "$path" "$Exclude" || echo "$path" >> "$Exclude"
    }
else
    add_exclude() { :; }
fi

tracked() {
    [ "$InGit" = yes ] && git -C "$Wt" ls-files --error-unmatch -- "$1" >/dev/null 2>&1
}

link_local() {
    local source="$1" path="$2" dest="$Wt/$2"
    if tracked "$path"; then
        echo "skip    $path (tracked by git)" >&2
    elif [ -L "$dest" ] && [ "$(readlink "$dest")" = "$source" ]; then
        add_exclude "/$path"
    elif [ -e "$dest" ] || [ -L "$dest" ]; then
        echo "skip    $path (already exists)" >&2
    else
        add_exclude "/$path"
        ln -s "$source" "$dest"
        echo "linked  $path"
    fi
}

# Generated Manager instructions contain device paths. Keep newly created entries local.
if [ -n "${WORKCRAFT_NEW_ENTRY:-}" ] && [ "$InGit" = yes ]; then
    if tracked "$WORKCRAFT_NEW_ENTRY"; then
        echo "Refusing to recreate a tracked entry: $WORKCRAFT_NEW_ENTRY" >&2
        exit 1
    fi
    add_exclude "/$WORKCRAFT_NEW_ENTRY"
    git -C "$Wt" check-ignore -q -- "$WORKCRAFT_NEW_ENTRY" || exit 1
fi

for dir in "$Wt/$AgentDir" "$Wt/$AgentDir/skills"; do
    if [ -L "$dir" ]; then
        echo "Refusing to write through symlinked directory: $dir" >&2
        exit 1
    fi
done
# Validate every required destination before switching roles. A skipped link
# must never let another project's knowledge masquerade as the requested skill.
Required=()
require_skill() {
    local source="$1" name="${1##*/}" prior
    local dest="$Wt/$AgentDir/skills/$name"
    for prior in "${Required[@]}"; do
        if [ "${prior##*/}" = "$name" ] && ! [ "$prior" -ef "$source" ]; then
            echo "Conflicting role and project skill: $name" >&2
            exit 1
        fi
    done
    if [[ -e "$dest" || -L "$dest" ]] && ! [ "$dest" -ef "$source" ]; then
        echo "Skill conflict at $dest. Preserved existing content; expected $source." >&2
        exit 1
    fi
    Required+=("$source")
}
for s in $Skills; do require_skill "$Src/skills/$s"; done
if [ -n "$Knowledge" ]; then
    for skill in "$Knowledge/"*; do
        [ -f "$skill/SKILL.md" ] || continue
        require_skill "$skill"
    done
fi

mkdir -p "$Wt/$AgentDir/skills"
for link in "$Wt/$AgentDir/skills/"*; do
    # A Manager home may already contain unrelated vault skills.
    [ "$Role" != manager ] || break
    [ -L "$link" ] || continue
    [[ "$(readlink "$link")" == "$Src"/skills/* ]] || continue
    tracked "$AgentDir/skills/${link##*/}" && continue
    rm "$link"
    echo "removed $link"
done
for skill in "${Required[@]}"; do
    link_local "$skill" "$AgentDir/skills/${skill##*/}"
done

# Some skills read shared checklists at ../../references/*.md
Refs="$AgentDir/references"
if [ -n "$Skills" ] && [ -d "$Src/references" ]; then
    link_local "$Src/references" "$Refs"
elif [ -L "$Wt/$Refs" ] && [ "$(readlink "$Wt/$Refs")" = "$Src/references" ] && ! tracked "$Refs"; then
    rm "$Wt/$Refs"
fi

for skill in "${Required[@]}"; do
    dest="$Wt/$AgentDir/skills/${skill##*/}"
    if [ ! -f "$dest/SKILL.md" ] || ! [ "$dest" -ef "$skill" ]; then
        echo "Unverified skill at $dest. Expected $skill." >&2
        exit 1
    fi
done

# Should print nothing: the links must never appear as changes.
if [ "$InGit" = yes ]; then git -C "$Wt" status --short -- "$AgentDir"; fi
exit 0
