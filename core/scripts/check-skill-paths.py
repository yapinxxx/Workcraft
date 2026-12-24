"""Compare generated path references without editing project-owned files."""

import os
from pathlib import Path
import re
import sys

root = Path(__file__).resolve().parents[2]
workflow = root / "workflows" / os.environ["WORKFLOW"]
knowledge = Path(os.environ["KNOWLEDGE"])
slug = os.environ["SLUG"]
paths = {name: os.environ[name] for name in ("WORKSPACE", "KNOWLEDGE", "OVERLAY")}
paths["WORKCRAFT"] = str(root)
issues = 0


def changed_paths(template, actual):
    """Check the generated field or inline command, ignoring unrelated owner notes."""
    values = dict(os.environ, **paths)
    header, _, body = actual.partition("\n---\n")
    # Examples are not active instructions. Keep the enclosing field for
    # wrapped references whose path starts on a continuation line.
    body = re.sub(r"^[ \t]*(`{3,}|~{3,}).*?^[ \t]*\1[ \t]*$", "", body, flags=re.M | re.S)
    changed = set()
    lines = template.splitlines()
    for index, line in enumerate(lines):
        keys = [key for key in paths if "{{" + key + "}}" in line]
        if not keys:
            continue
        # Bind the value to its field and delimiter, not a mention elsewhere.
        if line.startswith("description:"):
            before, token, after = line.partition("{{WORKSPACE}}")
            label = "description:"
            reference = before + token + after.partition(" - ")[0] + " - "
            source = header
        else:
            line = line.strip()
            label = line.partition("`")[0]
            last = max(line.rindex("{{" + key + "}}") for key in keys)
            reference = line[:line.index("`", last) + 1]
            if not label:
                label = lines[index - 1].strip()
                reference = label + " " + reference
                source = re.sub(r"\n[ \t]+(?=`)", " ", body)
            else:
                source = body
        expected = re.sub(r"{{(\w+)}}", lambda m: values[m[1]], reference)
        candidates = [s.strip() for s in source.splitlines() if s.strip().startswith(label)]
        if not candidates or not all(s.startswith(expected) for s in candidates):
            changed.update(keys)
    return sorted(changed)


for folder in (root / "core/skills", workflow / "skills"):
    for template in sorted(folder.glob("*/SKILL.md")):
        dest = knowledge / "skills" / f"{slug}-{template.parent.name}" / "SKILL.md"
        if not dest.is_file():
            # Bootstrap creates missing files, but never replaces a symlink.
            if dest.is_symlink():
                print(f"Repair generated skill link before setup: {dest}", file=sys.stderr)
                issues += 1
            elif sys.argv[1] == "--check-paths":
                print(f"Missing generated skill: {dest}", file=sys.stderr)
                issues += 1
            continue
        expected = template.read_text()
        actual = dest.read_text()
        review = changed_paths(expected, actual)
        if review:
            print(f"Review paths in {dest}: {', '.join(review)}", file=sys.stderr)
            issues += 1

if issues:
    sys.exit(f"{issues} skill file(s) need review. Check local edits before retrying setup.")
