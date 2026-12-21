#!/usr/bin/env python3
"""Read-only health check for a knowledge repo (workcraft core).

Reports, for Markdown docs in the repo (skills/ and archive/ excluded by default):
  - missing front matter (status / verified)
  - `verified` older than --days (default 90) for status: current
  - temporary docs (status: temporary) with their `expires` event, to check by hand
  - superseded docs without superseded_by
  - broken relative links (Markdown links to files that do not exist)
lists every PR/issue reference found in WORK.md, so their status can be checked in the forge,
and counts the commits the owner has not reviewed yet (since the git tag `reviewed`).

Usage (from the repo root):
  python3 -I skills/<slug>-knowledge-closeout/scripts/knowledge_check.py [--days 90] [--path FILE ...]
Exit code is 0; this only reports. Standard library only, no network.
"""
import argparse
import datetime as dt
import os
import re
import subprocess
import sys
from urllib.parse import unquote

LINK = re.compile(r'(?<!!)\[[^\]]*\]\((<[^>]+>|[^)\s]+)\)|!\[[^\]]*\]\((<[^>]+>|[^)\s]+)\)')
# `owner/repo#42` or a bare `#42`.
REF = re.compile(r'([\w.-]+/[\w.-]+)?#(\d{1,6})\b')
SKIP_DIRS = {".git", "skills", "archive", "templates"}
# Index and rule files at the repo root: they rarely change, and WORK.md's statuses are checked in the forge.
SKIP_ROOT_FILES = {"AGENTS.md", "README.md", "CLEANUP.md", "WORK.md"}
# Where this project's skills are linked from (filled in by new-project.sh; env var overrides).
SKILL_LINKS = os.path.expanduser(os.environ.get("KNOWLEDGE_SKILL_LINKS", "{{SKILLS_DIR}}"))


def repo_root():
    here = os.path.abspath(os.path.dirname(__file__))
    return os.path.abspath(os.path.join(here, "..", "..", ".."))


def front_matter(text):
    if not text.startswith("---\n"):
        return None
    end = text.find("\n---", 4)
    if end < 0:
        return None
    fields = {}
    for line in text[4:end].splitlines():
        if ":" in line and not line.lstrip().startswith("#"):
            key, val = line.split(":", 1)
            # A comment is "# text" after a space; "#" followed by a number (an issue reference) is a value.
            fields[key.strip()] = re.split(r"\s#(?:\s|$)", " " + val, maxsplit=1)[0].strip()
    return fields


def md_files(root, paths):
    if paths:
        return [os.path.abspath(p) for p in paths]
    out = []
    for d, dirs, files in os.walk(root):
        dirs[:] = [x for x in dirs if x not in SKIP_DIRS]
        out += [os.path.join(d, f) for f in files
                if f.endswith(".md") and not (d == root and f in SKIP_ROOT_FILES)]
    return sorted(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--days", type=int, default=90)
    ap.add_argument("--path", nargs="*")
    args = ap.parse_args()
    root = repo_root()
    today = dt.date.today()
    rel = lambda p: os.path.relpath(p, root)
    problems = {"no header": [], "stale": [], "temporary": [], "superseded w/o target": [], "broken link": []}

    for f in md_files(root, args.path):
        text = open(f, encoding="utf-8").read()
        fm = front_matter(text)
        if fm is None or "status" not in fm:
            problems["no header"].append(rel(f))
        else:
            status = fm.get("status", "")
            ver = fm.get("verified", "")
            if status == "current":
                try:
                    age = (today - dt.date.fromisoformat(ver)).days
                    if age > args.days:
                        problems["stale"].append(f"{rel(f)} (verified {ver}, {age} days)")
                except ValueError:
                    problems["stale"].append(f"{rel(f)} (no valid verified date)")
            if status == "temporary":
                problems["temporary"].append(f"{rel(f)} (expires: {fm.get('expires') or '?'})")
            if status == "superseded" and not fm.get("superseded_by"):
                problems["superseded w/o target"].append(rel(f))
        d = os.path.dirname(f)
        for m in LINK.finditer(text):
            target = (m.group(1) or m.group(2)).strip("<>")
            if re.match(r"^[a-z]+:", target) or target.startswith("#"):
                continue
            path = unquote(target.split("#")[0])
            if path and not os.path.exists(os.path.normpath(os.path.join(d, path))):
                problems["broken link"].append(f"{rel(f)} -> {target}")

    for name, items in problems.items():
        print(f"## {name}: {len(items)}")
        for i in items:
            print(f"  - {i}")

    work = os.path.join(root, "WORK.md")
    if os.path.exists(work):
        refs = sorted({(m.group(1) or "?", int(m.group(2))) for m in REF.finditer(open(work, encoding="utf-8").read())},
                      key=lambda x: (x[0], x[1]))
        print(f"## PR/issue references in WORK.md (check in the forge): {len(refs)}")
        for repo, num in refs:
            print(f"  - {repo}#{num}")

    print_unreviewed(root)
    print_skill_links(root)
    return 0


def print_skill_links(root):
    """The knowledge skills reach Claude through symlinks; a moved or renamed repo breaks them silently."""
    broken = []
    for name in sorted(os.listdir(os.path.join(root, "skills"))):
        link = os.path.join(SKILL_LINKS, name)
        want = os.path.realpath(os.path.join(root, "skills", name))
        if not os.path.islink(link):
            broken.append(f"{name}: no link in {SKILL_LINKS}")
        elif os.path.realpath(link) != want:
            broken.append(f"{name}: points to {os.readlink(link)}, not {want}")
    print(f"## skill links: {'OK' if not broken else 'BROKEN - tell the owner (relink the skills, see the workspace README)'}")
    for b in broken:
        print(f"  - {b}")


def print_unreviewed(root):
    """Commits since the tag `reviewed`, for the owner's Monday review."""
    def git(*a):
        r = subprocess.run(["git", "-C", root, *a], capture_output=True, text=True)
        return r.stdout.strip() if r.returncode == 0 else None
    if git("rev-parse", "--verify", "-q", "HEAD") is None:
        return
    base = "reviewed" if git("rev-parse", "--verify", "-q", "refs/tags/reviewed") else None
    log = git("log", "--format=%h %ad %s", "--date=short", f"{base}..HEAD" if base else "HEAD") or ""
    lines = [l for l in log.splitlines() if l]
    since = "since tag `reviewed`" if base else "no tag `reviewed` yet, so all commits"
    print(f"## unreviewed commits ({since}): {len(lines)}")
    for l in lines:
        print(f"  - {l}")


if __name__ == "__main__":
    sys.exit(main())
