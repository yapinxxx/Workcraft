#!/usr/bin/env bash
# Flag Mandarin-only words in fs-TW text, outside code blocks and `code spans`.
# Usage: tools/fs-tw-check.sh <file> [...]   Exit 1 when anything is found.
# Word list: profile/skills/explain-fs-tw/references/mandarin-to-taigi.tsv (column 1).
set -euo pipefail
Repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
List="$Repo/profile/skills/explain-fs-tw/references/mandarin-to-taigi.tsv"
[ $# -gt 0 ] || { echo "Usage: $0 <file> [...]" >&2; exit 2; }
python3 -I - "$List" "$@" <<'PY'
import re, sys
words = [l.split("\t")[0] for l in open(sys.argv[1], encoding="utf-8")
         if l.strip() and not l.startswith("#")]
taigi = {l.split("\t")[0]: l.split("\t")[1] for l in open(sys.argv[1], encoding="utf-8")
         if l.strip() and not l.startswith("#")}
found = 0
for path in sys.argv[2:]:
    in_code = False
    for n, line in enumerate(open(path, encoding="utf-8"), 1):
        if line.lstrip().startswith("```"):
            in_code = not in_code
            continue
        if in_code:
            continue
        text = re.sub(r"`[^`]*`", "", line)
        for w in words:
            if w in text:
                print(f"{path}:{n}: {w} -> {taigi[w]}")
                found += 1
print(f"fs-tw-check: {found} hit(s)" if found else "fs-tw-check: clean", file=sys.stderr)
sys.exit(1 if found else 0)
PY
