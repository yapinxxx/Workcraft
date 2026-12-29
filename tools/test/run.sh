#!/usr/bin/env bash
# Run the script tests: tools/test/run.sh [test_name ...]
# Each test_*.sh runs in its own temp HOME and is removed afterwards. Needs bash, git, python3.
set -u
Here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$Here"
Tests=("$@"); [ ${#Tests[@]} -gt 0 ] || Tests=(test_*.sh)
Passed=0; Failed=()
for t in "${Tests[@]}"; do
    t="${t%.sh}.sh"
    echo "== ${t%.sh}"
    Tmp="$(mktemp -d)" && : > "$Tmp/.workcraft-test-home" || exit 1
    if HOME="$Tmp" GIT_CONFIG_NOSYSTEM=1 bash "$t"; then Passed=$((Passed + 1)); else Failed+=("$t"); fi
    rm -rf "$Tmp"
done
echo
echo "passed ${Passed}/${#Tests[@]}${Failed:+, failed: ${Failed[*]}}"
[ ${#Failed[@]} -eq 0 ]
