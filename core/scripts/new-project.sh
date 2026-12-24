#!/usr/bin/env bash
# Start a project from workcraft: an overlay repo for the workspace files, linked into the
# workspace, and a knowledge repo with the project's skills.
#
# Usage: new-project.sh <project.env> [--dry-run|--check-paths]
#
# Reads the values from <project.env> (see projects/example/project.env), takes the templates of
# workflows/$WORKFLOW plus core/, fills every {{PLACEHOLDER}}, and writes:
#   $OVERLAY/    README.md ROLES.md CLAUDE.md AGENTS.md HANDOFF.template.md role-skills.conf
#                WORKFLOW-NOTES.md project.env .workcraft config/   (git init; private)
#   $WORKSPACE/  symlinks to those workspace files (the workspace folder is not a repo)
#   $KNOWLEDGE/  README.md AGENTS.md GOVERNANCE.md WORK.md CLEANUP.md templates/ skills/<slug>-* (git init)
# The product repo is never touched. Never overwrites: an existing file is reported and left alone.
# Adds the project's identifiers to the private leak-check deny-list (not for files inside workcraft).
# Leaves the agreement and profile in this repo for both agent entry points to reference.

set -euo pipefail
Root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
Core="$Root/core"

if [ $# -lt 1 ]; then
    echo "Usage: $0 <project.env> [--dry-run|--check-paths]" >&2
    exit 1
fi
Env="$1"; Dry="${2:-}"
if [ "$#" -gt 2 ] || [[ -n "$Dry" && "$Dry" != --dry-run && "$Dry" != --check-paths ]]; then
    echo "Expected --dry-run or --check-paths" >&2
    exit 1
fi
# shellcheck disable=SC1090
set -a; source "$Env"; set +a
TODAY="$(date +%F)"
Deny="$(bash "$Root/tools/deny-path.sh")"
WORKCRAFT="$Root"
WORKCRAFT_VERSION="$(git -C "$Root" describe --tags --always 2>/dev/null || echo unversioned)"
: "${COMMIT_LANG:=en-US}"
: "${WORKFLOW:=}"
Wf="$Root/workflows/$WORKFLOW"
if [ -z "$WORKFLOW" ] || [ ! -f "$Wf/ROLES.template.md" ]; then
    echo "WORKFLOW must name a folder in $Root/workflows/: $(ls "$Root/workflows" | grep -v README | tr '\n' ' ')" >&2
    exit 1
fi

Vars=(PROJECT SLUG WORKFLOW WORKSPACE OVERLAY MAIN_CHECKOUT KNOWLEDGE MAIN_BRANCH BRANCH_PREFIX FORGE ISSUE_REF VAULT SKILLS_DIR COMMIT_LANG TODAY WORKCRAFT WORKCRAFT_VERSION)
for v in "${Vars[@]}"; do
    if [ -z "${!v:-}" ]; then echo "missing $v in $Env" >&2; exit 1; fi
done
# Match the old team command only outside Markdown examples.
has_legacy_command() {
    awk '
        {
            sub(/^[[:space:]]+/, "")
            if (match($0, /^````*|^~~~~*/)) {
                mark = substr($0, 1, RLENGTH)
                if (!fence) fence = mark
                else if (index(mark, fence) == 1 && substr($0, RLENGTH + 1) ~ /^[[:space:]]*$/) fence = ""
                next
            }
        }
        !fence && /^4[.] Personal config,.*`~\/.+\/core\/scripts\/link-config[.]sh / { found = 1 }
        END { exit !found }
    ' "$1"
}

if [ "$WORKFLOW" = team-forge-pr ]; then
    Skill="$KNOWLEDGE/skills/$SLUG-worktree/SKILL.md"
    if [ -f "$Skill" ] && has_legacy_command "$Skill"; then
        echo "Review $Skill before setup. Keep local edits." >&2
        printf 'Replace only the old link-config.sh executable with "%s/core/scripts/link-config.sh" and retry.\n' "$Root" >&2
        exit 1
    fi
fi

python3 -I "$Core/scripts/check-skill-paths.py" "$Dry"
if [ "$Dry" = --check-paths ]; then
    echo "Generated skill path check passed."
    exit 0
fi

if [ "$WORKFLOW" = team-forge-pr ]; then
    MANAGER_HOME="$(python3 -I "$Core/scripts/placement.py" --manager-home)"
    echo "Manager home: $MANAGER_HOME"
fi

render() {  # render <src> <dst>
    local src="$1" dst="$2" text
    if [ -e "$dst" ] || [ -L "$dst" ]; then echo "exists  $dst (left alone)"; return; fi
    shift 2
    text="$(awk 'FNR == 1 && NR > 1 { print "" } { print }' "$src" "$@")"
    for v in "${Vars[@]}"; do text="${text//\{\{$v\}\}/${!v}}"; done
    if grep -q '{{[A-Z_]*}}' <<<"$text"; then
        echo "unfilled placeholder in $src: $(grep -o '{{[A-Z_]*}}' <<<"$text" | sort -u | tr '\n' ' ')" >&2
        exit 1
    fi
    if [ "$Dry" = --dry-run ]; then echo "would write $dst"; return; fi
    mkdir -p "$(dirname "$dst")"
    printf '%s\n' "$text" > "$dst"
    [ -x "$src" ] && chmod +x "$dst"
    echo "wrote   $dst"
}

link() {  # link <file in overlay> <link in workspace>
    local src="$1" dst="$2"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then echo "ok      $dst"; return; fi
    if [ -e "$dst" ] || [ -L "$dst" ]; then echo "exists  $dst (not linked; move it into the overlay by hand)"; return; fi
    if [ "$Dry" = --dry-run ]; then echo "would link $dst -> $src"; return; fi
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    echo "linked  $dst -> $src"
}

# Overlay: this project's workflow files, under version control, outside the product repo
render "$Wf/WORKSPACE-README.template.md"    "$OVERLAY/README.md"
while read -r client entry _; do
    [[ -n "$client" && "$client" != '#' ]] || continue
    # Only clients with an import syntax have an imports file; the others read the listed files.
    Imports=()
    [ ! -f "$Core/agents/$client.imports.md" ] || Imports=("$Core/agents/$client.imports.md")
    render "$Core/agents/workspace.template.md" "$OVERLAY/$entry" "${Imports[@]}" \
        "$Core/agents/$client.md" "$Core/agents/ACTIONS.md" "$Wf/RULES.template.md"
    link "$OVERLAY/$entry" "$WORKSPACE/$entry"
done < "$Core/agents/clients.conf"
render "$Wf/ROLES.template.md"               "$OVERLAY/ROLES.md"
render "$Wf/role-skills.conf"                "$OVERLAY/role-skills.conf"
render "$Core/workspace/HANDOFF.template.md" "$OVERLAY/HANDOFF.template.md"
render "$Core/workspace/WORKFLOW-NOTES.template.md" "$OVERLAY/WORKFLOW-NOTES.md"
if [ "$Dry" != --dry-run ]; then
    mkdir -p "$OVERLAY/config"
    [ -e "$OVERLAY/config/.gitkeep" ] || touch "$OVERLAY/config/.gitkeep"
    [ -e "$OVERLAY/project.env" ] || { cp "$Env" "$OVERLAY/project.env"; echo "wrote   $OVERLAY/project.env"; }
    if [ ! -e "$OVERLAY/.workcraft" ]; then
        printf 'version=%s
source=%s
adopted=%s
' "$WORKCRAFT_VERSION" "$WORKCRAFT" "$TODAY" > "$OVERLAY/.workcraft"
        echo "wrote   $OVERLAY/.workcraft"
    fi
    [ -d "$OVERLAY/.git" ] || { git -C "$OVERLAY" init -q -b main && echo "git init $OVERLAY"; }
fi

# Workspace: links only
for f in README.md ROLES.md HANDOFF.template.md role-skills.conf WORKFLOW-NOTES.md; do
    link "$OVERLAY/$f" "$WORKSPACE/$f"
done

# Knowledge repo
render "$Core/knowledge/README.template.md"     "$KNOWLEDGE/README.md"
render "$Core/knowledge/AGENTS.template.md"     "$KNOWLEDGE/AGENTS.md"
render "$Core/knowledge/GOVERNANCE.template.md" "$KNOWLEDGE/GOVERNANCE.md"
render "$Core/knowledge/WORK.template.md"       "$KNOWLEDGE/WORK.md"
render "$Core/knowledge/CLEANUP.template.md"    "$KNOWLEDGE/CLEANUP.md"
for t in "$Core"/knowledge/templates/*.md; do
    render "$t" "$KNOWLEDGE/templates/$(basename "$t")"
done
for SkillRoot in "$Core/skills" "$Wf/skills"; do
    [ -d "$SkillRoot" ] || continue
    (cd "$SkillRoot" && find . -type f -not -path '*/__pycache__/*' -printf '%P\n') | while read -r Rel; do
        Skill="${Rel%%/*}"
        render "$SkillRoot/$Rel" "$KNOWLEDGE/skills/$SLUG-$Skill/${Rel#*/}"
    done
done
for d in areas decisions proposals; do
    if [ "$Dry" != --dry-run ]; then mkdir -p "$KNOWLEDGE/$d"; touch "$KNOWLEDGE/$d/.gitkeep"; fi
done
if [ "$Dry" != --dry-run ] && [ ! -d "$KNOWLEDGE/.git" ]; then
    git -C "$KNOWLEDGE" init -q -b main && echo "git init $KNOWLEDGE"
fi

# Leak check: this project's identifiers go into the private deny-list, so none of them can
# enter workcraft. Skipped for project files kept inside workcraft (the example, or a project
# whose names are not private).
case "$(cd "$(dirname "$Env")" && pwd)/" in
    "$Root"/*) echo "deny-list unchanged ($Env is inside workcraft)" ;;
    *)
        Ids=("$PROJECT" "$SLUG" "$MAIN_CHECKOUT" "${ISSUE_REF%%#*}")
        [[ "$FORGE" == *.* ]] && Ids+=("$FORGE")
        if [ "$Dry" = --dry-run ]; then
            echo "would add to $Deny: ${Ids[*]}"
        else
            mkdir -p "$(dirname "$Deny")"; [ -e "$Deny" ] || install -m 600 /dev/null "$Deny"
            Added=()
            for id in "${Ids[@]}"; do
                [ -n "$id" ] || continue
                re="$(sed 's/[][\\.*^$()+?{}|]/\\&/g' <<<"$id")"
                [ ${#id} -lt 5 ] && re="\\b$re\\b"   # short ids only as whole words
                grep -qxF -- "$re" "$Deny" && continue
                [ ${#Added[@]} -eq 0 ] && printf '# %s (new-project.sh %s)\n' "$PROJECT" "$TODAY" >> "$Deny"
                echo "$re" >> "$Deny"; Added+=("$id")
            done
            echo "deny-list $Deny: added ${Added[*]:-nothing new}"
            echo "  public names among them (e.g. workcraft itself, your forge account)? allow the exact phrase in"
            echo "  ${WORKCRAFT_ALLOW:-$HOME/.config/workcraft/allow-words}"
        fi
        ;;
esac

cat <<EOF

Next steps (manual, on purpose):
  1. Clone the product repo:   git clone <url> "$WORKSPACE/$MAIN_CHECKOUT"
  2. Link the project skills for the agent you use:
     Claude Code: mkdir -p "$SKILLS_DIR" && for s in "$KNOWLEDGE"/skills/*; do ln -sfn "\$s" "$SKILLS_DIR/"; done
     Then open Claude Code once in "$WORKSPACE" and approve the external files, or the rules stay unloaded.
     Codex: "$Root/core/scripts/role-skills.sh" "$WORKSPACE" none codex "$KNOWLEDGE"
     For Codex sessions in a worktree, use its path and role in place of "$WORKSPACE" and none.
  3. Follow ROLES.md for the first assignment. Run configure-role.sh with the private project settings.
  4. Personal config for worktrees (.envrc, .vscode …): put it in "$OVERLAY/config/", then per worktree
     $Root/core/scripts/link-config.sh "$OVERLAY/config" <worktree>
  5. Review, then commit both repos (record the version):
     git -C "$OVERLAY"   add -A && git -C "$OVERLAY"   commit -m "docs: start from workcraft $WORKCRAFT_VERSION"
     git -C "$KNOWLEDGE" add -A && git -C "$KNOWLEDGE" commit -m "docs: start from workcraft $WORKCRAFT_VERSION"
EOF

if [ "$WORKFLOW" = team-forge-pr ]; then
    echo "For Claude Code, replace codex with claude."
    printf 'Manager setup: MANAGER_HOME=%q %q %q manager codex\n' "$MANAGER_HOME" "$Core/scripts/configure-role.sh" "$Env"
fi
