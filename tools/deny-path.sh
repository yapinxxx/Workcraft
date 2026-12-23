#!/usr/bin/env bash
# Resolve paths against the same Workcraft checkout even from a different directory.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
path="${WORKCRAFT_DENY:-}"
if [ -z "$path" ]; then
    path="$(git -C "$root" config --path --get workcraft.denyFile)" || {
        status=$?
        [ "$status" -eq 1 ] || exit "$status"
    }
fi
path="${path:-$HOME/.config/workcraft/deny-words}"
[[ "$path" = /* ]] || path="$root/$path"
path="$(realpath -m -- "$path")"
case "$path" in
    "$root"|"$root"/*) echo "Keep the private deny-list outside Workcraft." >&2; exit 1 ;;
esac
printf '%s\n' "$path"
