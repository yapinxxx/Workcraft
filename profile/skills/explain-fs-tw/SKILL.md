---
name: explain-fs-tw
description: Write or re-explain text in fs-TW (Taiwanese Hokkien, Taigi) in MOE-recommended Hanji. Use whenever the owner says "explain in fstw", "fstw", "in Taigi", "台語", asks for an fs-TW version of a reply or document (e.g. GUIDE.fs-TW.md, a result page), or reviews fs-TW text. "fstw" always means Taigi, never Mandarin (zh-TW).
---

# Explain in fs-TW

The owner reads en-US to practise it and fs-TW to be sure of the meaning. An fs-TW version is a
**parallel text**: they put the two side by side, so it must say the same thing in the same shape.

## Mirror the source

- Same headings, paragraphs, bullets, tables and order as the en-US text, sentence for sentence
  where possible. Nothing added, nothing dropped, no new summary.
- "explain in fstw" with no other text means the **previous en-US reply**.
- Unchanged: code blocks, commands, paths, identifiers, commit and PR numbers, URLs, file names,
  and text meant for pasting elsewhere (PR bodies, issue drafts, code).
- Technical terms with no everyday Taigi word stay in en-US: commit, branch, PR, merge, rebase,
  worktree, review, eval, skill, template, repo, tag. Inflect nothing; Taigi grammar around them.
- As short as the en-US text.

## Write Taigi, not Mandarin

- Taigi words and grammar, MOE-recommended Hanji (教育部臺灣台語常用詞辭典): 佇, 毋, 袂, 予,
  个, 佮, 攏, 猶, 閣, 共, 揣, 囥, 提, 遮, 遐, 按怎, 啥物, 這馬. One script: no POJ glosses
  after Hanji (full POJ only when asked).
- The common traps, Mandarin → Taigi, are in
  [references/mandarin-to-taigi.tsv](references/mandarin-to-taigi.tsv). Read it before writing a
  long text.
- Typical shapes: 「猶未做」 not 「還沒做」; 「我共你講」 not 「我告訴你」; 「欲改無？」 for a yes/no
  question; 「若是…就…」 for conditions; 「予人拒絕」 for passive.
- Language names as codes: en-US, zh-TW, fs-TW — also inside fs-TW text.
- Keep "owner" in English for the person responsible for a project or workflow.
  Reserve 頭家 for an employer. Use 是按怎 for "why" and translate the surrounding
  sentence naturally.

## Check

For a file, run `tools/fs-tw-check.sh <file>` from the workcraft repo: it flags the Mandarin-only
words of the list outside code, and an en-US pronoun left before Hanji ("I已經" for 我已經).
Fix every hit or keep it only when it is part of a quoted name.
