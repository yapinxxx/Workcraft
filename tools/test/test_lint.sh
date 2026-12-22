# Static checks on the templates and skills: placeholders, required files, front matter, syntax.
. "$(dirname "$0")/lib.sh"
cd "$Repo"
Vars="$(sed -n 's/^Vars=(\(.*\))$/\1/p' core/scripts/new-project.sh)"

# Every {{X}} in a template or skill is one new-project.sh fills.
Unknown=""
for p in $(grep -rhoE '\{\{[A-Z_]+\}\}' core workflows --exclude=new-project.sh | sort -u | tr -d '{}'); do
    grep -qw "$p" <<<"$Vars" || Unknown+="$p "
done
eq "every placeholder is in Vars" "" "$Unknown"

# Every placeholder is documented in core/README.md.
Undoc=""
for p in $Vars; do grep -q "{{$p}}\|\`$p\`" core/README.md || Undoc+="$p "; done
eq "every Vars entry documented in core/README.md" "" "$Undoc"

# Every workflow provides the required files and is listed in workflows/README.md.
for wf in workflows/*/; do
    wf="${wf%/}"; n="${wf#workflows/}"
    for f in README.md ROLES.template.md WORKSPACE-README.template.md CLAUDE.template.md AGENTS.template.md role-skills.conf skills/worktree/SKILL.md; do
        check "$n provides $f" test -f "$wf/$f"
    done
    check "$n listed in workflows/README.md" grep -q "($n/README.md)" workflows/README.md
    check "$n CLAUDE imports the agreement" grep -q '@.*core/agreement/AGREEMENT.md' "$wf/CLAUDE.template.md"
    eq    "$n AGENTS rules match CLAUDE rules" \
          "$(sed -n '/^## Rules/,$p' "$wf/CLAUDE.template.md")" "$(sed -n '/^## Rules/,$p' "$wf/AGENTS.template.md")"
    check "$n has a none role" grep -qE '^none( |$)' "$wf/role-skills.conf"
done

# Each SKILL.md: front matter with name = <slug>-<folder> and a description.
for s in core/skills/*/SKILL.md workflows/*/skills/*/SKILL.md; do
    d="$(basename "$(dirname "$s")")"
    eq "$s starts with front matter" "---" "$(head -1 "$s")"
    eq "$s name matches folder" "{{SLUG}}-$d" "$(sed -n 's/^name: //p' "$s" | head -1)"
    check "$s has a description" grep -qE '^description: .{40,}' "$s"
done

# Personal skills: plain name = folder.
for s in profile/skills/*/SKILL.md; do
    d="$(basename "$(dirname "$s")")"
    eq "$s name matches folder" "$d" "$(sed -n 's/^name: //p' "$s" | head -1)"
    check "$s has a description" grep -qE '^description: .{40,}' "$s"
done

# Standalone picture: well-formed SVG.
for f in docs/*.svg; do
    check "$f is valid XML" python3 -I -c "import sys,xml.dom.minidom as m; m.parse(sys.argv[1])" "$f"
done

# Scripts parse.
for f in core/scripts/*.sh tools/*.sh tools/hooks/* tools/test/*.sh; do
    check "bash -n $f" bash -n "$f"
done
for f in $(find core -name '*.py'); do
    check "python compiles $f" python3 -I -c "import ast,sys; ast.parse(open(sys.argv[1]).read())" "$f"
done
if command -v shellcheck >/dev/null; then
    check "shellcheck core/scripts tools" shellcheck -S warning core/scripts/*.sh tools/*.sh tools/test/*.sh
fi
done_test
