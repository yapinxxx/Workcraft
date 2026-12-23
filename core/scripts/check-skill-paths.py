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
for folder in (root / "core/skills", workflow / "skills"):
    for template in sorted(folder.glob("*/SKILL.md")):
        dest = knowledge / "skills" / f"{slug}-{template.parent.name}" / "SKILL.md"
        if not dest.is_file():
            if sys.argv[1] == "--check-paths":
                print(f"Missing generated skill: {dest}", file=sys.stderr)
                issues += 1
            continue
        expected = template.read_text()
        actual = dest.read_text()
        # Compare path tokens only. Never assume a locally edited file can be replaced.
        review = []
        for key, value in paths.items():
            count = expected.count("{{" + key + "}}")
            if not count:
                continue
            pattern = r'(?<![\w./-])' + re.escape(value) + r'(?=/|[\s"`]|$)'
            if len(re.findall(pattern, actual)) < count:
                review.append(key)
        if review:
            print(f"Review paths in {dest}: {', '.join(review)}", file=sys.stderr)
            issues += 1

if issues:
    sys.exit(f"{issues} skill file(s) need review. Check local edits before retrying setup.")
