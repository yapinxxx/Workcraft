#!/usr/bin/env bash
# Usage: configure-role.sh <trusted-project.env> <role> <client> [worktree]
set -euo pipefail
if (( $# < 3 || $# > 4 )); then
    echo "Usage: $0 project.env role client [worktree]" >&2
    exit 1
fi
here="$(cd "$(dirname "$0")" && pwd)"
set -a
# shellcheck disable=SC1090
source "$1"
set +a
exec python3 -I "$here/placement.py" "$2" "$3" "${4:-}"
