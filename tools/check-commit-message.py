"""Validate a Git commit message or a pull request intended for squash merging."""
import argparse
import json
import re
import sys
from pathlib import Path

HEADINGS = ("Why", "Root cause", "How", "Impact", "Verification")
REQUIRED = ("Why", "How", "Verification")
SUBJECT = re.compile(r"[a-z][a-z0-9-]*\([a-z0-9][a-z0-9._/-]*\)!?: \S.*")


def reject(reason):
    raise ValueError(reason)


def check_message(lines):
    if not lines:
        reject("write a subject and a body")
    subject = lines[0]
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


def check_commit(lines):
    subject = lines[0] if lines else ""
    if re.match(r"^(fixup|squash|amend)! \S", subject):
        return
    if subject.startswith('Revert "') and any(line.startswith("This reverts commit ") for line in lines):
        return
    check_message(lines)


def check_pr(payload):
    if isinstance(payload, dict) and "pull_request" in payload:
        payload = payload["pull_request"]
    if not isinstance(payload, dict):
        reject("expected a pull request JSON object")
    title = payload.get("title")
    body = payload.get("body")
    if not isinstance(title, str) or len(title.splitlines()) != 1 or title != title.strip():
        reject("provide a single-line PR title")
    if not isinstance(body, str) or not body.strip():
        reject("write a PR body with Why, How and Verification")
    if "<!--" in body:
        reject("replace the template comments with concrete bullets or remove unused sections")
    check_message([title, "", *body.splitlines()])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    inputs = parser.add_mutually_exclusive_group()
    inputs.add_argument("--pr-file", type=Path, help="check a local title, blank line and Markdown body")
    inputs.add_argument("--pr", action="store_true", help="read PR JSON on stdin")
    args = parser.parse_args()
    try:
        if args.pr_file:
            lines = args.pr_file.read_text(encoding="utf-8").splitlines()
            if len(lines) < 2 or lines[1]:
                reject("leave a blank line between the PR title and body")
            check_pr({"title": lines[0], "body": "\n".join(lines[2:])})
            print("PR draft passed the squash message check.")
        elif args.pr:
            check_pr(json.load(sys.stdin))
        else:
            check_commit(sys.stdin.read().splitlines())
    except (ValueError, OSError) as error:
        source = "PR content" if args.pr or args.pr_file else "commit-msg"
        template = ".github/pull_request_template.md" if args.pr or args.pr_file else "tools/commit-template.txt"
        sys.exit(f"{source}: {error}\nSee {template} and tools/README.md.")


if __name__ == "__main__":
    main()
