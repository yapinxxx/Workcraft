"""Resolve a project role before writing client-specific entries or links."""

import hashlib
import os
import tempfile
from pathlib import Path
import re
import subprocess
import sys

CORE = Path(__file__).resolve().parents[1]
AGENTS = CORE / "agents"
ENV = os.environ


def absolute(value, name):
    if not value or not Path(value).is_absolute():
        sys.exit(f"Set {name} to an absolute path in the private project settings.")
    return Path(value).resolve()


def manager_home(workflow):
    if workflow == "notes-vault":
        vault = absolute(ENV.get("VAULT"), "VAULT")
        home = absolute(ENV.get("MANAGER_HOME", vault), "MANAGER_HOME")
        if not home.is_relative_to(vault):
            sys.exit("The Vault Manager belongs inside VAULT.")
        return home
    if workflow != "team-forge-pr":
        sys.exit("This workflow has no Manager.")
    if ENV.get("OVERLAY"):
        sys.exit("Rename OVERLAY to LEEWAY in the team settings before configuring roles.")
    workspace = Path(ENV["WORKSPACE"]).resolve()
    value = ENV.get("MANAGER_HOME")
    if not value and sys.stdin.isatty():
        print("Choose one external Manager folder (absolute path): ", end="", file=sys.stderr)
        value = input().strip()
        print("Keep this MANAGER_HOME in your private project settings for future runs.", file=sys.stderr)
    home = absolute(value, "MANAGER_HOME")
    if home.is_relative_to(workspace) or workspace.is_relative_to(home):
        sys.exit("Select a separate Manager folder outside the code workspace.")
    for key in ("LEEWAY", "KNOWLEDGE"):
        if ENV.get(key) and home.is_relative_to(Path(ENV[key]).resolve()):
            sys.exit(f"Keep the Manager outside {key}.")
    return home


def manager_record(workflow):
    """Share a local last-known home across clients, without recording paths in Git."""
    root = ENV["VAULT" if workflow == "notes-vault" else "WORKSPACE"]
    identity = f"{workflow}:{Path(root).resolve()}:{ENV['SLUG']}"
    key = hashlib.sha256(identity.encode()).hexdigest()
    return Path.home() / ".local/state/workcraft/managers" / key


def check_manager_move(workflow, home):
    record = manager_record(workflow)
    if record.exists():
        prior = record.read_text()
        if prior != str(home) and ENV.get("WORKCRAFT_CONFIRM_MANAGER_FROM") != prior:
            sys.exit(f"Manager previously activated at {prior}\n"
                     f"Requested home: {home}\n"
                     "Confirm the intended home with the owner. To change it, rerun once "
                     "with WORKCRAFT_CONFIRM_MANAGER_FROM set to the previous path.")
    return record


def remember_manager(record, home):
    if record.exists() and record.read_text() == str(home):
        return
    record.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(mode="w", dir=record.parent, delete=False) as f:
        f.write(str(home))
    os.replace(f.name, record)


def rows(path):
    for line in path.read_text().splitlines():
        if line.strip() and not line.lstrip().startswith("#"):
            yield line.split()


def configure(role, client, fallback):
    workflow = ENV["WORKFLOW"]
    if workflow not in ("team-forge-pr", "solo-fork", "notes-vault"):
        sys.exit("Unknown workflow.")
    clients = {key: (file, folder) for key, file, folder in rows(AGENTS / "clients.conf")}
    if client not in clients or not re.fullmatch("[a-z][a-z0-9-]*", role):
        sys.exit("Unknown client or invalid role.")
    entry, folder = clients[client]
    for key in ("PROJECT", "SLUG"):
        if not ENV.get(key):
            sys.exit(f"Missing {key}")
    if workflow != "notes-vault":
        absolute(ENV.get("WORKSPACE"), "WORKSPACE")
    if workflow == "notes-vault" and role != "manager":
        sys.exit("Only Manager placement is available for notes-vault.")
    if role == "manager":
        home = manager_home(workflow)
        record = check_manager_move(workflow, home)
    else:
        key = role.upper().replace("-", "_") + "_HOME"
        home = absolute(ENV.get(key) or fallback, key)
        if not home.is_dir():
            sys.exit("Select an existing role folder or worktree.")
        if workflow == "team-forge-pr":
            manager = manager_home(workflow)
            if home.is_relative_to(manager) or manager.is_relative_to(home):
                sys.exit("A code role cannot replace the Manager.")

    wf = CORE.parent / "workflows" / workflow
    conf = wf / "role-skills.conf"
    if workflow == "notes-vault" or (workflow == "team-forge-pr" and role in ("manager", "coordinator")):
        conf = AGENTS / "management.conf"
    elif ENV.get("WORKSPACE"):
        local = Path(ENV["WORKSPACE"]) / "role-skills.conf"
        if local.is_file():
            conf = local
    if ENV.get("ROLE_SKILLS_CONF"):
        conf = absolute(ENV["ROLE_SKILLS_CONF"], "ROLE_SKILLS_CONF")
    skills = next((items for name, *items in rows(conf) if name == role), None)
    if skills is None:
        sys.exit(f"Unknown role {role} in {conf}")
    source = absolute(ENV.get("ROLE_SKILLS_SRC", Path.home() / "github-project/agent-skills"),
                      "ROLE_SKILLS_SRC")
    for skill in skills:
        if not (source / "skills" / skill / "SKILL.md").is_file():
            sys.exit(f"Missing skill: {skill}")
    args = [str(CORE / "scripts/role-skills.sh"), str(home), role, client]
    if ENV.get("KNOWLEDGE"):
        knowledge = absolute(ENV["KNOWLEDGE"], "KNOWLEDGE")
        if not (knowledge / "skills").is_dir():
            sys.exit("Missing project knowledge skills.")
        resume = knowledge / "skills" / f"{ENV['SLUG']}-knowledge-resume" / "SKILL.md"
        if not resume.is_file():
            sys.exit(f"Missing required project resume skill: {resume}")
        args.append(str(knowledge))

    create_entry = False
    if role == "manager":
        path = home / entry
        text = manager_entry(workflow, client, folder, skills)
        if path.is_symlink() or (path.exists() and not path.is_file()):
            sys.exit(f"Preserved non-regular entry: {path}")
        create_entry = not path.exists()
        if not create_entry and text.strip() not in path.read_text():
            print(f"Preserved {path}. Review and include this block before rerunning:\n{text}")
            sys.exit(2)
    home.mkdir(parents=True, exist_ok=True)
    env = dict(ENV, WORKCRAFT_ROLE_MAP=str(conf), WORKCRAFT_NEW_ENTRY=entry if create_entry else "")
    subprocess.run(args, check=True, env=env)
    for skill in skills:
        if not (home / folder / "skills" / skill).samefile(source / "skills" / skill):
            sys.exit(f"Existing local skill conflicts with {skill}. Review it before starting.")
    if role == "manager":
        if create_entry:
            with path.open("x") as stream:
                stream.write(text)
        remember_manager(record, home)
    else:
        print(f"Read the workflow entry in {ENV['WORKSPACE']}/{entry} and local instructions.")
    print(f"{client}: start {role} in {home}")


def manager_entry(workflow, client, folder, skills):
    project = ENV["PROJECT"]
    slug = ENV["SLUG"]
    purpose = ("Manage this vault's intake, priorities and project handoffs."
               if workflow == "notes-vault" else
               "Read the Coordinator's Outbox. Report evidence, blockers and next actions. "
               "Leave code changes to the assigned roles.")
    body = [f"# {project} Manager", purpose,
            "Keep one report here. Only the owner confirms completion and approves filing.",
            f"Follow {CORE}/agreement/AGREEMENT.md and {CORE.parent}/profile/PROFILE.md.",
            f"Role skills in {folder}/skills: " + ", ".join(skills)]
    if ENV.get("KNOWLEDGE"):
        body.append(f"Read confirmed decisions and project skills from {ENV['KNOWLEDGE']}.")
    body.extend([(AGENTS / f"{client}.md").read_text().replace("{{SLUG}}", slug).strip(),
                 (AGENTS / "ACTIONS.md").read_text().strip()])
    return "\n\n".join(body) + "\n"


if __name__ == "__main__":
    if sys.argv[1:] == ["--manager-home"]:
        print(manager_home(ENV["WORKFLOW"]))
    else:
        configure(*sys.argv[1:])
