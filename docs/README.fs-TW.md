# workcraft

[en-US](../README.md) · **fs-TW**

這是我佮 AI coding agent 做伙設定佮經營軟體專案的方式。內底有角色、workspace 的配置、知識系統，佮 agent 愛守的工課規則。啥物專案攏會當對遮開始，我起頭的專案嘛攏照這套行。

**Knowledge-System** 是會當獨立使用的 kit，予人記錄專案的決策、交接佮筆記。Workcraft 建立專案的時，會用遮附的 templates 佮 skills。[Knowledge-System ê GitHub repo](https://github.com/yapinxxx/Knowledge-System)。

## 是按怎有這个 repo

1. 這套 workflow 是我對逐个做過的專案慢慢整理出來的。
2. 逐條規則背後的原因攏對我的經驗來。別人會當讀著遮的規則，毋過彼寡經驗袂當抄。
3. 感覺佗位有欠缺，抑是專案用落去有學著代誌，我就共這套 workflow 閣改進。
4. 我重視軟體工程，所以一直加新的工具佮技術來予伊閣較可靠。
5. 我會看別人的 workflow，閣佮家己的比較。逐个人的想法無仝款，做出來的 workflow 就有家己的款式。

## 我按怎用

1. **起頭**：對這个 repo 揀一款 workflow 來開始新專案。
2. **做工課**：照這款 workflow 做，有欠缺的所在就記落來。
3. **分款**：逐條 finding 標做 `[general]`（仝款的專案嘛用會著）抑是 `[custom]`（干焦這个專案用會著）。
4. **改**：General 的 finding 用來改進這个 repo，custom 的干焦改專案家己的複本。
5. **收尾**：專案停用抑是已經穩定，就共這擺對 workflow 學著的代誌記佇遮。
6. **閣開始**：後一个仝款的專案就對改進過的 workflow 開始。

這个 repo 有幾款 workflow，予無仝款的專案揀。專案起頭揀一款，收尾閣共伊改進。我平常時嘛會直接改這个 repo。

| 部分 | 資料夾 | 啥人用 | 內底有啥物 |
| --- | --- | --- | --- |
| **Core** | [`core/`](../core/README.md) | 逐个專案攏用會著 | 逐款 workflow 共用的 agreement、知識系統、改進流程佮腳本。無專案的名佮細節。 |
| **Workflows** | [`workflows/`](../workflows/README.md) | 逐款對應一種專案 | 角色、workspace 文件佮 worktree skill。有 `team-forge-pr` 佮 `solo-fork`。 |
| **Profile** | [`profile/`](../profile/PROFILE.md) | 我家己，逐个專案攏用 | 語言、commit 佮報告的偏好，閣有個人的 skill（`explain-fs-tw`）。 |
| **Projects** | [`projects/`](../projects/README.md) | 各專案家己用 | 寫各專案無仝的值（`project.env`）佮另外的筆記。有私人資料的專案，共 overlay 囥佇家己的私人 repo。 |
| **Tools** | [`tools/`](../tools/README.md) | 這个 repo 用 | Leak check（pre-commit）、腳本測試佮 skill eval。 |

- 欲知影按怎設定佮使用，請看[使用指南（fs-TW）](GUIDE.fs-TW.md)抑是[使用指南（en-US）](GUIDE.md)。
- 欲看版本佮改過啥物，請看 [CHANGELOG.md](../CHANGELOG.md)。
- 欲知影逐部分按怎接做伙佮是按怎按呢做，請看 [ARCHITECTURE.md](../ARCHITECTURE.md)。

## 開始一个新專案

```bash
cp projects/example/project.env projects/<name>/project.env   # or keep it in a private repo
$EDITOR projects/<name>/project.env                           # fill in the values
core/scripts/new-project.sh projects/<name>/project.env
```

腳本會建立下跤的檔案，已經有的檔案袂蓋掉。

- **Workspace**（`$WORKSPACE`）有 `README.md`、`ROLES.md`、`CLAUDE.md`、`AGENTS.md`、`HANDOFF.template.md` 佮 `WORKFLOW-NOTES.md`。`CLAUDE.md` 佮 `AGENTS.md` 共各自 ê agent 指去仝一份 agreement 佮 profile。
- **Knowledge repo**（`$KNOWLEDGE`）是一个新的 Git repo，有 `README.md`、`GOVERNANCE.md`、`AGENTS.md`、`WORK.md`、`CLEANUP.md`、`templates/`，閣有 core 的四个 skill 佮你揀的 workflow 的 worktree skill。腳本會共專案的值填入去。

腳本會印出猶愛手動做的步驟。共程式碼 clone 入去 workspace、連專案的 skill，閣建立 vault 資料夾。

欲予 Codex 揣著 skill，抑是欲更新本底就有 ê workspace，請看[用 Codex](GUIDE.fs-TW.md#用-codex)。

## Placeholder

Template 用 `{{NAME}}` 做 placeholder。`new-project.sh` 會用 `project.env` 的值共伊換掉。逐个 placeholder 的意思佇 [core/README.md](../core/README.md#placeholders)。

## 平常時按怎改進 workflow

- **做工課的時**，`<slug>-workflow-feedback` skill 共逐條 finding 記佇專案的 `WORKFLOW-NOTES.md`，標 `[general]` 抑是 `[custom]`。Custom 的干焦改彼个 workspace。
- **逐禮拜檢查佮專案收尾的時**，共 general finding 內底的專案細節提掉，閣提出改法。答應了就佇遮改，佇 `CHANGELOG.md` 的 *Unreleased* 記一逝，review 了才 commit。
- **專案收尾的時**，佇 `retros/<YYYY-MM>-<kind-of-project>.md` 寫一篇 retro。
- **Leak check** 會用 repo 外口的私人 deny-list（`~/.config/workcraft/deny-words`）來檢查逐筆 commit。Clone 了設定一擺 `git config core.hooksPath tools/hooks`。Pre-push hook 會檢查規个 Git 歷史。Repo 的 owner 愛先檢查頭家對個人專案的規定，用 `git config workcraft.policy-checked <date>` 記落來，hook 才會予 push。

## 這个 repo 的規則

- **Core 保持通用。** 公司、產品、主機、同事佮 issue 的名攏莫囥入來。例用編的值（像 `Acme`、`#42`）。對專案學著的規則佇遮寫做通用的規則，專案家己的經過留佇伊的 knowledge repo。
- **Profile 囥個人的偏好。** 帳號密碼、主機資料佮頭家的資料攏莫囥入來。
- **規則佇遮改。** `new-project.sh` 抄去專案的檔案，會當照專案的需要家己改。Agreement 佮 profile 攏對這个 repo import。
- **Commit 用 en-US 的 Conventional Commits。** 格式是 `type(scope): subject`。Scope 用頂層資料夾的名（`core`、`profile`、`projects`、`docs`）。莫加 AI co-author trailer。
