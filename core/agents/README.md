# Client adapters

The same workflow can be used by both clients. Edit the workflow's
`RULES.template.md` once. Put cross-client handoff, approval and recovery behavior
in [ACTIONS.md](ACTIONS.md). A client adapter describes how to follow that contract.

To add a client, register its short name, entry filename and local directory in
`clients.conf`. Add a matching Markdown file with skill invocation, a discovery
fallback and the independent review procedure. Keep permissions in the shared
contract. Client-specific syntax cannot grant permission to act.

Run `bash tools/test/run.sh test_lint test_new_project test_role_skills`.
Compare generated entries and test a fresh client session separately before
claiming support. Existing workspace entries are preserved. Generate into a
temporary workspace to review an upgrade and carry local edits forward.
