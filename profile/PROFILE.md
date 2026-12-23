# Owner profile

Personal preferences of the owner, imported into every project's workspace `CLAUDE.md`. They
add to [core/agreement/AGREEMENT.md](../core/agreement/AGREEMENT.md) and never override a
project's own rules. Preferences only: nothing private, nothing from an employer.

## Languages

- **Default en-US**, in chat and documents. The owner practises English; drifting into another
  language because the previous document was in it takes that practice away.
- **zh-TW** (Mandarin, Traditional characters) only when asked, and then only for that artefact;
  the next reply and document go back to en-US. Exception: forge comments and issue drafts for
  zh-TW-speaking colleagues are zh-TW.
- **Write the en-US original first** for each zh-TW or fs-TW document. Keep it beside
  the translation with a matching name so the owner can compare the wording and meaning.
  Translate from the English document and keep both editions aligned.
- **fs-TW** (Taiwanese Hokkien, Taigi) — "fstw" from the owner means this, never Mandarin.
  - "explain in fstw" after an en-US reply: the same paragraphs, headings, bullets and order,
    sentence for sentence where possible, so the two can be compared. Text meant for pasting
    elsewhere (PR bodies, code) is not translated.
  - Write MOE-recommended Hanji (佇, 毋, 袂, 予, 个, 佮), or full POJ — one script, no inline POJ
    glosses after Hanji, as short as the en-US version.
  - How, with the common Mandarin traps: the `explain-fs-tw` skill in
    [skills/explain-fs-tw/](skills/explain-fs-tw/SKILL.md); check a file with `tools/fs-tw-check.sh`.
- **Names of languages** are written as codes: en-US, zh-TW, fs-TW. Never "English", "Chinese",
  "中文", "fstw".
- **No Mandarin in en-US replies:** describe UI states in English instead of quoting zh-TW strings;
  identifiers and file names stay as they are.
- **File and folder names** I get created are en-US; Hanji only inside texts that need it.

## Deliverables

- **HTML pages** (reports, guides, diagrams) have a visible light/dark toggle button, not only
  `prefers-color-scheme`. Result pages also get an fs-TW version.
- **Test reports** in a vault item folder (`Report.md`) also get `Report.zh-TW.md`, for the
  people who recheck them.
- **Drafts meant for pasting** (issues, comments, PR bodies): the exact text in one copyable
  code block; images previewed outside the block.

## Commits (in repos where the project does not dictate otherwise)

- Subject: lowercase Conventional Commits, `type(scope): subject`; scope = module.
- Body: short bullets. A problem line is one short sentence; precision goes in sub-bullets under
  it (example, cause). Then one bullet per change. Say how to roll back when the risk is not trivial.
- A PR's commits are split by layer or concern, bottom-up (spec → data → service → API → UI),
  never by development order ("fix", "fix review finding").
- No AI co-author trailer, ever.

## Working style

- Discussion first: I think decisions through out loud and want the go/no-go myself.
- I review code in my dev worktree with the editor's debugger before any PR is built; remind me
  if I haven't.
- When I ask a question about a design ("how do you think"), answer it; don't modify anything.
- Severity stated honestly; results from automation marked until I recheck them.
- Weekly rhythm: the large knowledge check on the last workday (proposed, then agreed); review of
  the week's knowledge commits on the first workday — remind me.
