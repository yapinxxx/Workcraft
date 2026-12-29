# workcraft 使用說明

按怎設定 workcraft、對伊開始一个專案、逐工按怎用，閣按怎共學著的代誌送轉來。en-US 版：
[GUIDE.md](GUIDE.md)。逐部分是按怎做按呢：[../ARCHITECTURE.md](../ARCHITECTURE.md)。

## 1. workcraft 是啥物

一个個人的 repo，內底是**佮 AI coding agent 做伙做工課的 workflow**：啥人做啥物（角色）、逐个角色佇佗位做（workspace 佮 worktree）、知識按怎保存（knowledge repo 佮 vault），閣有 agent 愛守的規則。專案毋是共一套框架抄過去；伊揀一款 workflow，填伊家己的值，閣一直改進家己佮 workcraft。

專案按怎對 workcraft 起出來，伊學著的閣按怎流轉來：

```mermaid
flowchart LR
    subgraph WC["workcraft repo"]
        core["core/<br/>agreement · 知識系統 · 改進循環 · 腳本"]
        wf["workflows/<br/>team-forge-pr · solo-fork"]
        prof["profile/<br/>我的偏好 · 個人的 skill"]
        tools["tools/<br/>leak check · 測試 · eval"]
    end
    subgraph P["一个專案"]
        env["project.env<br/>（私人）"]
        ov["Leeway repo（私人）<br/>ROLES · CLAUDE · WORKFLOW-NOTES"]
        kn["knowledge repo<br/>WORK.md · areas · decisions · skills"]
        ws["workspace 資料夾<br/>symlink＋程式的 checkout"]
        prod["產品的 repo<br/>（永遠袂動著）"]
    end
    np[["new-project.sh"]]
    env --> np
    core --> np
    wf --> np
    np -- "template 填一擺" --> ov
    np -- "template 填一擺" --> kn
    ov -. symlinks .-> ws
    prod --- ws
    core -. "逐擺 session 攏 import" .-> ws
    prof -. "逐擺 session 攏 import" .-> ws
    ov -- "[general] finding" --> harvest(["harvest：<br/>提掉名、owner 答應"])
    harvest -- "答應的規則" --> core
    harvest -- "答應的規則" --> wf
    tools -. "逐个 commit 攏檢查" .-> WC
```

干焦欲看圖，有 icon 佮說明：[architecture.fs-TW.svg](architecture.fs-TW.svg)（en-US 版：[architecture.svg](architecture.svg)）。

| 詞 | 意思 |
|---|---|
| **Workflow** | 經營一種專案的方式：`team-forge-pr`（團隊的 repo、有 review 的 PR）抑是 `solo-fork`（一个人佇 fork 頂懸做） |
| **Template** | 有 `{{PLACEHOLDERS}}` 的檔案，抄入去專案、填一擺就好 |
| **Imported** | 專案逐擺攏對 workcraft 讀的檔案（agreement、profile），永遠袂抄 |
| **Leeway** | 專案私人的 git repo，囥伊的 workflow 檔案，用 symlink 連入去 workspace |
| **Knowledge repo** | 專案的筆記：工課目錄、area 筆記、決定，閣有伊的 skill |
| **Finding** | Workflow 做毋著抑是欠缺的所在，標 `[general]` 抑是 `[custom]` |

## 2. 頭一擺的設定

```bash
git clone <your copy> ~/github-project/workcraft && cd ~/github-project/workcraft
git config user.name "<personal name>"; git config user.email "<personal email>"   # never a work identity
git config core.hooksPath tools/hooks                  # leak check before every commit
mkdir -p ~/.config/workcraft && $EDITOR ~/.config/workcraft/deny-words && chmod 600 ~/.config/workcraft/deny-words
tools/test/run.sh                                      # all tests should pass
```

Deny-list 一逝一个 regex：頭家、產品、主機佮同事的名。伊囥佇 repo 外口，因為這份清單本身就是私人的。無這份清單，逐个 commit 攏會予人拒絕。`new-project.sh` 會共逐个新專案的名加入去。

先擋，才予你知影是公開的物件過。`~/.config/workcraft/allow-words`（嘛是私人的，無嘛會使）囥會當通過 deny-list 的詞，比如這个 repo 家己的名，抑是你 forge 的帳號。一逝寫一个詞。大細寫攏會過，標點愛仝款。`acme/tools` 予彼个 slug 過，毋過單獨的 `acme` 猶是會擋。

仝一个 hooks 資料夾閣有一个 pre-push hook：伊會檢查規个歷史，你若猶未檢查頭家對個人 repo 的規定、閣家己用 `git config workcraft.policy-checked <YYYY-MM-DD>` 記落來，伊就毋予 push。干焦 push 去個人的私人 remote，永遠莫 push 去頭家的伺服器。

個人的 skill（隨在你，一台機器設一擺）：`ln -s ~/github-project/workcraft/profile/skills/* ~/.claude/skills/`。

## 3. 開始一个專案

1. **揀一款 workflow**（[`workflows/README.md`](../workflows/README.md)）：團隊的 repo、有 review 的 PR → `team-forge-pr`；你家己 fork 別人的專案 → `solo-fork`。
2. **寫伊的值：** 共 [`projects/example/project.env`](../projects/example/project.env) 抄去一个私人的所在（有頭家資料的專案，永遠袂囥佇這个 repo），填名、slug、路徑、main branch、forge、vault、commit 的語言。
3. **先看，才跑：**
   ```bash
   core/scripts/new-project.sh <path>/project.env --dry-run
   core/scripts/new-project.sh <path>/project.env
   ```
   伊會寫 Leeway 佮 knowledge repo，共 Leeway 的檔案連入去 workspace，已經有的檔案永遠袂蓋掉（伊會講 `exists`，囥咧無動）。
4. **做伊印出來的手動步驟：** 共程式 clone 入去 workspace、連專案的 skill、起頭一个 vault 資料夾、共個人的設定（`.envrc`、`.vscode`）囥入去 `Leeway/config/`。佇 workspace 開一擺 Claude Code，允准外口的檔案；猶未允准進前，共用的規則袂載入。
5. **Review 了 commit** Leeway 佮 knowledge repo：`docs: start from workcraft <version>`。

產品的 repo 永遠袂去動著。伊的 git 歷史袂有個人的檔案。

### 用 Codex

欲共 Codex ê 指示檔加落去本底就有 ê 專案，用本底 ê `project.env` 行 `new-project.sh`。
先加 `--dry-run` 看會建立啥物。Workspace 若本底就有 `AGENTS.md`，家己共新指示合入去。

佇 Workcraft checkout 內底，用 `project.env` ê 路徑來行。

```bash
core/scripts/role-skills.sh "$WORKSPACE" none codex "$KNOWLEDGE"
core/scripts/role-skills.sh "$WORKTREE" "$ROLE" codex "$KNOWLEDGE"
```

頭一逝共專案 skill 連入去 workspace 根目錄。第二逝共專案佮角色 ê skill 連入去揀好 ê
worktree。`WORKTREE` 填彼个路徑，`ROLE` 照 workspace ê `role-skills.conf` 揀。共用 ê 角色
skill 若囥佇 `~/github-project/agent-skills` 以外 ê 所在，就設定 `ROLE_SKILLS_SRC`。
Git worktree ê 連結用本機設定排除。
用 `$<slug>-knowledge-resume` 確認 session 揣會著彼个 skill。

若直接佇產品 worktree 開 Codex，共 workspace ê `AGENTS.md` 完整路徑、角色佮交接資料交予伊。
Codex 會對產品 checkout 揣產品 ê 指示，閣照你交代 ê 路徑讀 Workcraft ê 指示。

## 4. 逐工的工課

| 時機 | 你做啥物 | 啥物共你鬥相共 |
|---|---|---|
| 開始抑是接續一項工課 | 叫伊接續；agent 會先讀 WORK.md、area 筆記佮 forge | `<slug>-knowledge-resume` |
| 一个決定、一个根本原因、一个陷阱 | 講「共這記起來」；伊會入去 vault 筆記抑是 knowledge repo | `<slug>-knowledge-capture` |
| 予一个角色開新的 worktree | 叫伊開；一个角色一个功能一个資料夾 | `<slug>-worktree`、`role-skills.sh`、`link-config.sh` |
| 流程出毛病 | 講本底應該按怎；伊會變做一條 finding | `<slug>-workflow-feedback` |
| 工課做煞／拜五 | 叫伊收尾抑是做逐禮拜的檢查 | `<slug>-knowledge-closeout` |

Agent 愛守的規則對 `core/agreement/AGREEMENT.md` 佮 `profile/PROFILE.md` 來，由 workspace 的 `CLAUDE.md` import，所以遮改一擺，逐个專案隨就有。

## 5. 改進的循環

1. **記：** 逐條 finding 是 Leeway 的 `WORKFLOW-NOTES.md` 內底的一逝，標 `[general]`（仝款的專案會閣發生）抑是 `[custom]`（干焦這个專案），狀態 `open`。
2. **Custom：** agent 提出欲按怎改專案家己的複本；你答應；狀態 `applied`。
3. **General（逐禮拜抑是上尾）：** agent 共伊改寫，提掉專案的名，留原因，講伊應該囥佇 workcraft 的佗一个檔案，閣予一个毋知專案的審查者檢查（過關檢查）；狀態 `proposed`。你揀好／欲改／放棄。
4. **冷靜期：** 你講好就變做 `approved`；規則佇私人的 Leeway 等上無 7 工，才閣做第二擺過關檢查，你嘛閣讀一擺。
5. **入去 workcraft：** 猶原有過的規則佇遮改，佇 `CHANGELOG.md` 的 *Unreleased* 記一逝，過 leak check、review 了 commit；狀態 `harvested`。
6. **專案結束：** 佇 `retros/<YYYY-MM>-<kind-of-project>.md` 寫一篇 retro，用專案的種類號名，永遠袂用伊真正的名。

## 6. 版本佮更新專案

- 一批改好閣測過，抑是有專案欲開始用抑是欲更新進前，workcraft 才 tag（[`CHANGELOG.md`](../CHANGELOG.md)）。1.0 以前，會害著舊用法的改變是升 MINOR。
- 逐个 Leeway 攏佇 `.workcraft` 記伊是對佗一个版本開始的。
- **更新**（刁工猶無腳本）：讀兩个版本中間的 CHANGELOG，才 `git diff <old>..<new> -- core workflows/<workflow>`，共你欲愛的改變用手搬入去 Leeway 佮 knowledge repo 的 skill。Import 的檔案（agreement、profile）會家己更新。

### 對 OVERLAY 升級

逐份咧用的 `project.env` 攏愛共 `OVERLAY` 改做 `LEEWAY`，有用著這个變數的所在嘛愛改。
資料夾佮連結照原本的留咧。若有佇 shell 匯出 `OVERLAY`，愛先提掉。
若猶有舊設定，團隊角色的設定就會停落來。

設定進前，先跑 `bash core/scripts/new-project.sh <path>/project.env --check-paths`。
workflow-feedback 舊的標示會當繼續用。若有路徑予伊標出來，共彼个欄位佮設定的所在
比對看覓，家己改過的文字愛留咧。

## 7. 工具

| 工具 | 用途 |
|---|---|
| `tools/leak-check.sh` | 逐个 commit 進前會跑；`--all` 檢查規个 repo；`--history` 檢查逐个 commit（pre-push hook） |
| `tools/test/run.sh` | 腳本佮 template 的測試，免錢；commit `core/`、`workflows/`、`tools/` 進前跑 |
| `tools/evals/run.sh` | Skill eval；本底是試跑，`--yes` 才會開額度 |
| `tools/fs-tw-check.sh` | 掠出 fs-TW 文章內底干焦華語用的詞 |

詳細：[`tools/README.md`](../tools/README.md)。

## 8. 定定問的問題

- **我會當直接改專案的 ROLES.md 無？** 會，透過 workspace 的連結改；伊會落佇 Leeway。若是這个改變對別的專案嘛有幫助，共伊記做 `[general]`。
- **腳本講 `exists`。** 伊永遠袂蓋掉。用手共檔案徙走抑是合起來，才閣跑一擺。
- **Commit 予 leak check 擋起來。** 共彼逝改寫做一般的講法；莫共 deny-list 放鬆。
- **若是無一款 workflow 適合，欲用佗一款？** 對上倚的彼款開始；上尾，retro 會講伊是按怎無適合，新的 workflow 就會當對遐生出來。
