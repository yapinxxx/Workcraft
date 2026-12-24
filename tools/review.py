"""Summarize local Git comparisons or one Workcraft test log without a model."""

import argparse
from collections import defaultdict
import json
import re
import subprocess
import sys


def git(*args):
    return subprocess.run(["git", *args], stdout=subprocess.PIPE, check=True).stdout


def resolve(ref):
    return git("rev-parse", "--verify", "--end-of-options", ref + "^{commit}").decode().strip()


def branches(base, refs):
    """Compare committed changes only. Shared files are review hints, not conflicts."""
    start = resolve(base)
    lines = [f"base {base} {start[:12]} (local commits only)"]
    owners = defaultdict(list)
    for ref in dict.fromkeys(refs):
        tip = resolve(ref)
        fork = git("merge-base", start, tip).decode().strip()
        count = int(git("rev-list", "--count", f"{fork}..{tip}"))
        paths = git("diff", "--no-renames", "--name-only", "-z", fork, tip).split(b"\0")[:-1]
        lines.append(f"{ref} {tip[:12]} | commits {count} | paths {len(paths)}")
        for path in paths:
            owners[path].append(ref)
    shared = sorted(p for p, names in owners.items() if len(names) > 1)
    lines.append(f"{len(owners)} distinct paths | {len(shared)} shared")
    for path in shared[:10]:
        lines.append(f"{json.dumps(path.decode(errors='surrogateescape'))} | {', '.join(owners[path])}")
    if len(shared) > 10:
        lines.append(f"{len(shared) - 10} more shared paths")
    print("\n".join(lines))


def log(stream):
    """Read a single run. Never echo test diagnostics or local paths."""
    suites = []
    failures = set()
    footer = None
    for raw in stream:
        line = raw.rstrip()
        if not line:
            continue
        if footer:
            raise ValueError("expected one complete test run")
        if line.startswith("== "):
            if not re.fullmatch(r"== test_[a-zA-Z0-9_-]+", line):
                raise ValueError("unexpected suite header")
            suites.append(line[3:])
        elif line.startswith("passed "):
            footer = re.fullmatch(r"passed (\d+)/(\d+)(?:, failed: (.+))?", line)
            if not footer or not suites:
                raise ValueError("invalid test summary")
        elif re.match(r"\s*FAIL(?:\s|$)", line):
            if not suites:
                raise ValueError("failure outside a suite")
            failures.add(suites[-1])
    if not footer:
        raise ValueError("missing test summary")
    passed, total = map(int, footer.group(1, 2))
    failed = (footer[3] or "").split()
    names = [f"{name}.sh" for name in suites]
    if (total != len(names) or passed + len(failed) != total
            or len(set(names)) != total or len(set(failed)) != len(failed)
            or not set(failed) <= set(names)
            or any(f"{s}.sh" not in failed for s in failures)):
        raise ValueError("inconsistent test summary")
    print(f"passed {passed}/{total}" + (", failed: " + " ".join(failed) if failed else ""))
    return int(bool(failed))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    compare = commands.add_parser("branches", help="list local tips and shared paths")
    compare.add_argument("base")
    compare.add_argument("refs", nargs="+")
    report = commands.add_parser("log", help="summarize one tools/test/run.sh log")
    report.add_argument("file", nargs="?", type=argparse.FileType("r", errors="replace"),
                        default=sys.stdin)
    args = parser.parse_args()
    try:
        if args.command == "log":
            return log(args.file)
        branches(args.base, args.refs)
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        print(f"review: {error}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
