# Helpers sourced by every test_*.sh. Each test runs with HOME set to a fresh temp dir, so the
# example project.env ($HOME/src/...) and git's global config both point inside it.
set -u
# Tests delete and overwrite files in HOME: only accept one that run.sh created.
if [ ! -f "$HOME/.workcraft-test-home" ]; then
    echo "Refusing to use $HOME as a test home. Run: tools/test/run.sh $(basename "$0" .sh)" >&2
    exit 2
fi
Repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
Fails=0

ok()   { echo "  ok    $1"; }
fail() { echo "  FAIL  $1" >&2; Fails=$((Fails + 1)); }
check() {  # check <name> <command...>: passes when the command succeeds
    local name="$1"; shift
    if "$@" >/dev/null 2>&1; then ok "$name"; else fail "$name"; fi
}
check_not() {  # check_not <name> <command...>: passes when the command fails
    local name="$1"; shift
    if "$@" >/dev/null 2>&1; then fail "$name"; else ok "$name"; fi
}
eq() {  # eq <name> <expected> <actual>
    if [ "$2" = "$3" ]; then ok "$1"; else fail "$1 (expected '$2', got '$3')"; fi
}
done_test() { [ "$Fails" -eq 0 ]; exit $?; }

# example_env <workflow>: a project.env for the example project, printed path
example_env() {
    local env="$HOME/acme.env"
    sed "s|^WORKFLOW=.*|WORKFLOW=$1|" "$Repo/projects/example/project.env" > "$env"
    echo "$env"
}

# fake_skills: a stand-in for the agent-skills clone holding every skill any workflow names
fake_skills() {
    local src="$HOME/fake-agent-skills" s
    for s in $(cat "$Repo"/workflows/*/role-skills.conf | grep -Ev '^(#|$)' | cut -d' ' -f2- ); do
        mkdir -p "$src/skills/$s" && echo "# $s" > "$src/skills/$s/SKILL.md"
    done
    mkdir -p "$src/references"
    echo "$src"
}

# repo <path>: an empty git repo with one commit
repo() {
    mkdir -p "$1" && git -C "$1" init -q -b main &&
        git -C "$1" -c user.name=t -c user.email=t@example.invalid commit -q --allow-empty -m init
}
