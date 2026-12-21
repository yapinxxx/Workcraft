"""Validate Workcraft commit messages after Git strips editor comments."""
import re
import sys
from pathlib import Path

HEADINGS = ("Why", "Root cause", "How", "Impact", "Verification")
REQUIRED = ("Why", "How", "Verification")
SUBJECT = re.compile(r"[a-z][a-z0-9-]*\([a-z0-9][a-z0-9._/-]*\)!?: \S.*")


def reject(reason):
    sys.exit(f"commit-msg: {reason}\nSee tools/commit-template.txt and tools/README.md.")


def check_message(lines):
    if not lines:
        reject("write a subject and a body")
    subject = lines[0]
    if re.match(r"^(fixup|squash|amend)! \S", subject):
        return
    if subject.startswith('Revert "') and any(line.startswith("This reverts commit ") for line in lines):
        return

    template = Path(__file__).with_name("commit-template.txt").read_text().splitlines()
    if subject == template[0] or not SUBJECT.fullmatch(subject):
        reject("use a scoped subject such as feat(skills): retain project links")
    if len(lines) < 2 or lines[1]:
        reject("leave a blank line after the subject")

    prompts = {line[2:] for line in template if line.startswith("# - ")}
    sections = {}
    current = None
    for line in lines[2:]:
        if not line:
            continue
        heading = re.fullmatch(r"\*\*(.+)\*\*", line)
        if heading:
            current = heading[1]
            if current not in HEADINGS or current in sections:
                reject(f"unexpected or repeated heading {current}")
            sections[current] = []
        elif current is None:
            reject("start the body with **Why**, then add **How** and **Verification**")
        elif line.startswith("- "):
            content = line[2:].strip().lower().strip(" .?!")
            if line in prompts or content in {"", "todo", "tbd", "fill in", "n/a"}:
                reject(f"replace the placeholder under **{current}**")
            sections[current].append(line)
        elif current == "Verification" and re.match(r"^(?:BREAKING CHANGE|[\w-]+): \S", line):
            continue
        else:
            reject("put each explanation on a '- ' bullet under its heading")

    missing = [name for name in REQUIRED if name not in sections]
    if missing:
        reject("missing sections: " + ", ".join(missing))
    if list(sections) != [name for name in HEADINGS if name in sections]:
        reject("use this heading order: " + ", ".join(HEADINGS))
    for name, bullets in sections.items():
        if not bullets:
            reject(f"add a bullet under **{name}**")


check_message(sys.stdin.read().splitlines())
