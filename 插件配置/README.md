# 插件配置（把「设置」也一起搬到新机器）

> **定位**：给**新的 DSH（插件没装、或没装全）**用。装哪些插件、怎么装、怎么验 → 看同目录的 [`DSH-插件安装清单.md`](DSH-插件安装清单.md)（§1 装什么 → §2 前置 → §3 怎么装 → §4 怎么验）；**本文件只负责「装完之后的设置」**，照它拷贝就能连插件与界面设置一起复原。**2026-11-02 起安装原文也放在本目录** —— 所以这个文件夹可以原样转发／搬走：先照原文 §1–§4 装插件，再照本文件搬设置。
> **状态**：维护中（随宿主与插件升版重抄快照；当前时点见下一行）。
> **入口**：[安装原文](DSH-插件安装清单.md)｜[上层导读](../README.md)
> **快照时点**：**2026-12-03**，本机桌面版 profile（`C:\Users\xuanb\.dsh\profiles\desktop`），宿主 `0.2.2-rc.5`。同一天原文 §1.1 是 **21 条插件／37 个挂载 id**。
> ⚠️ **这里没有任何凭据**：API key、账号 token、第三方 secret **都不在本目录**（也不许抄进工作区任何文件）。新机器上重新登录、重新填 key。
> ⚠️ 本目录的文件都是**文本/JSON/YAML**，不含二进制、不含数据库、不含用量账目。

---

## 1. 三步用法

1. **先装插件**：按 [`DSH-插件安装清单.md`](DSH-插件安装清单.md) §1–§4 装完，并逐个核对挂载 id（§4.1）。
2. **拷配置**：按下面第 2 节选路线（A 整份 / B 只搬插件 / C 只搬插件自有配置文件）。
3. **重启宿主**：桌面版**重启整个应用**；普通 profile 重启 `dsh web`。然后刷新界面（客户端插件热挂载不完整时，重启才能看到设置页）。

---

## 2. 文件表

| 文件 | 放到哪（原件路径） | 是什么 |
|---|---|---|
| `DSH-插件安装清单.md` | 不用放（它本身是说明书，读它就行） | **安装原文**：装什么／怎么装／怎么验（2026-11-02 起从上层目录搬进来；21 个插件／37 个挂载 id） |
| `cordis.patch.yml` | `<DSH_HOME>\profiles\<P>\cordis.patch.yml`（覆盖/合并） | 桌面版 profile 的**用户层覆盖全量快照**：**29 条顶层 entry**（2026-12-03 原样复制；**28 个有效 id**〔`univer` 被重复覆盖一次〕，无失效行，见第 4 节）。含插件条目 **＋ 宿主自带条目**（界面/模型/权限等） |
| `cordis.patch.plugins-only.yml` | 同上（追加到你的 `cordis.patch.yml` 顶层数组） | **只含插件相关的 14 条**（13 个 id，`univer` 两条；从上面那份摘出）。新机器/版本不同时**推荐用这份** |
| `status-rotator.config.json` | `%DSH_HOME%\status-rotator\config.json` | 状态文案插件（第 10 条）：字号 15、鲸尾动效、弹幕关、防重复 20、启用词库包 11 个、自定义包 `reverse-proxy`、`settingsVersion: 3` |
| `billion-context.config.json` | `~\.config\billion-context\billion-context.json` | billion-context（第 6 条）：`{"providers":{},"compress":{}}`（全默认，本机没改过） |
| `cost-meter.config.json` | `%DSH_HOME%\storages\cost-meter\ledger.json` 的 **`config` 块** | 成本插件（第 11 条）：人民币 ¥、`position: dock`、4 位小数、汇率自动（快照 `6.6719`，2026-11-13 取；`peakTimeZone: auto`）、峰时 `[{1,4},{6,10}]` ＋ 节假日表、预算 `¥300/月`、`historyDays: 180`、`localSavings`、`planQuotaStyle: bars`、`codingPlans`。**已剔除 `prices` 价格表**（本机那份约 25 万字节，插件内置且会自行同步，不必抄） |
| `whale-widget.json` | `%DSH_HOME%\.dshw-size.json`（**原件名就叫 `.dshw-size.json`**） | 鲸鱼挂件（第 1 条）：`scale 1`、音效开/音量 0.4/音效组 duck、`usageMode: ledger`、气泡与按下动效开、回合成本提示、滚动间隔 10px、菜单按钮隐藏 |

> **注意 `cost-meter` 那份不是独立配置文件**：它的设置就写在账本 `ledger.json` 的 `config` 键里，而那份账本**同时含全部用量与金额**（本机约 2.0 MB）。所以只抄 `config` 里你认的键，**不要整份覆盖**。文件里的 `_说明`／`_来源` 是给读的人看的，拷的时候忽略。

---

## 3. 三条路线，怎么选

- **路线 A —— 整份 `cordis.patch.yml`（29 条）**：只在**宿主版本相同**、并且想连界面（字号/主题/会话显示）、默认模型与推理档位、权限预设、语音转文字等一起复原时用。它覆盖了很多宿主自带 entry，新机器上若已有自己的值，先看清楚再覆盖。
- **路线 B —— `cordis.patch.plugins-only.yml`（14 条／13 个 id）**：**推荐**。只碰插件相关条目，宿主自带设置保持新机器自己的默认。
- **路线 C —— 只搬第 2 节的四个插件配置文件**：最保守；插件行为默认，只恢复那几个插件的偏好。

三条路线可以叠加：B ＋ C 是最常见的组合。

**粘贴步骤（A/B 通用）**

1. 先备份目标：把现有 `<DSH_HOME>\profiles\<P>\cordis.patch.yml` 复制到工作区 `DR\workspace-dr\` 一类位置并按 `MANIFEST-<年>.md` 登记（本工作区现行约定，见 `HowtouseWorkspace/` §4.1；旧的 `backfile\` 已整体移入 `DR\history\` 只读）。
2. 用文本编辑器把选中的条目**合并进顶层 YAML 数组**（不要嵌套到别的条目里）。**顺序不影响生效**。
3. 保存 → **重启宿主** → 打开设置页逐项核对（见第 6 节）。

> `cordis.patch.yml` 里 `!!js` 表达式（例如 `disabled: !!js …`）会按宿主代码求值，属于正常语法，别删。

---

## 4. 条目归属：29 条里哪些与插件相关（＝路线 B 那 14 条／13 个 id）

| 条目 id | 归属 | 对应原文 §1.1 |
|---|---|---|
| `better-sidebar` | 插件 | 第 3 条 `dsh-better-sidebar`（`agentOpenTools: false` ＋ 8 项 `guideOrder`） |
| `univer` | 插件 | 第 9 条 `dsh-univer-office`（两个预览开关都设 `false`） |
| `prompt-enhance` | 插件 | 第 5 条 `dsh-prompt-enhance`（`maxOutputTokens: 8192`） |
| `mnemon` | 插件 | 第 12 条 `dsh-mnemon`（`storageScope: workspace`、`runtimeUserScope: global`、嵌入走 OpenAI 协议但 `apiKey` 为空串、`recallQuality: strict-v1`） |
| `mnemon-strategy-auto-capture`／`mnemon-strategy-light-context` | 插件 | 第 12 条的记忆策略（包默认停用，本机显式 `disabled: false` 打开） |
| `dsh-context` | 插件 | 第 4 条（`defaultOverviewRange: 30d`） |
| `michengai-btw` | 插件 | 第 13 条（`disabled: false`＝显式启用） |
| `copylee-computer-use` | 插件 | 第 19 条 `@copylee/dsh-computer-use`（`accessMode: per-app`／`sessionMode: off`／`overlay: true`／`hostWindow: pet`／`workMode: collab`／`cdpEnabled: true`） |
| `skills-manager` | 插件 | 第 18 条 `@michengai/dsh-skills-manager`（`disabled: false`＝显式启用） |
| `dsh-rewind-plugin` | 插件 | 第 15 条（`disabled: false`＝显式启用） |
| `agent-preset-registry` | 宿主自带 entry，插件用 | 选 `dsh-ops` 的预设（`default: standard`／`selectedDefault: ops-ptc`） |
| `web` | 宿主自带 entry，插件用 | 第 8 条 `dsh-free-search` 把它设为 `searchProvider: ddg`（`fetchProvider: fs-quality-fetch`） |

**其余 15 条不在路线 B 里**（14 条宿主自带 entry ＋ `univer` 的重复覆盖 1 条）：`ui-settings-account`／`ui-chat`／`ui-settings`／`ui-theme`／`ui-conversation`／`subagent`（`maxActiveSubagents: 6`）／`ui-settings-general`／`llm-pi-ai`／`agent-default-model`（`deepseek-official/deepseek-flash` ＋ `reasoningEffort: high`）／`speech-to-text`／`llm-deepseek-account`／`permission`（三档预设，默认 `workspace-write`）／`pwsh-sandbox`（`timeoutMs: 60000`，给 `dsh-ops` 的 shell 工具面）／`web-search-deepseek`（`maxUses: 10`）。

> **第 21 条 `dsh-purge-community` 不在这 14 条里**：它的配置全在包内 `cordis.patch.yml`（profile 的 patch 里没有 `dsh-purge` 条目），换机器时装上插件就带上默认值；要改就去改包内那份或它的设置页。
>
> 为什么以前有这些「旧覆盖」：0.4.4 之前 `dsh-ops` 插的是 `dsh-ops-shell/file/ptc/discovery` 等独立 id；0.5.4 起包内**只插单行 `dsh-ops`**，预设、discovery、resultCache、panel、tui 全变成它的 `config` 开关。profile 里残留的旧行宿主已不认识，启动只打 `patch: entry "…" not found`（无害）——**2026-11-16 已按作者批准把这 13 个失效 id／15 条失效 entry 全部删除**（清理前后 `--dump-config` 逐字节相同）；新机器干净安装本来就没有这几条。

---

## 5. 明确不要抄的东西

| 路径 | 为什么 |
|---|---|
| `%DSH_HOME%\.credentials.yaml` | 真凭据（API key、账号 token） |
| `%DSH_HOME%\storages\cost-meter\ledger.json` 全量 | 用量账目 ＋ 数十万字节价格表；只抄 `config` 键 |
| `.mnemon\`（`mnemon.db`、`documents\`、`runtime\` 的 USER.md／MEMORY.md／memories.json） | 记忆内容属个人数据，要搬记忆就在新机器重建空间，别拷 DB |
| `%DSH_HOME%\rewind-snapshots\` | 临时回退快照，装完重启即有 |
| `%DSH_HOME%\.dshw-usage.json`（123 KB） | 余额/用量历史；`.dshw-turn.json` 是自增序号，也不用 |
| `%DSH_HOME%\sessions\` | 会话记录 |
| `%DSH_HOME%\status-rotator\bank.remote.json`（约 100 KB） | 词库包缓存，插件会自己下载 |
| 目标 profile 的 `pnpm-lock.yaml` | 不锁版本（原文「版本策略」）：新机器当场解析更好；只有要逐字节复刻依赖时才抄 |
| `~\.modlens\config.json` | 那个插件本机已卸载，只剩空文件 |

---

## 6. 装完怎么核

1. **数条目**：`cordis.patch.plugins-only.yml` 应有 **14** 个 `- id:`（13 个 id，`univer` 两条），`cordis.patch.yml` 应有 **29** 个（无失效行）。
2. **看设置页**：每个装了插件的条目都该有对应设置区（`prompt-enhance`、「状态文案」、免费搜索、cost-meter、`dsh-univer-office`、`mnemon`「记忆」卡片）。
3. **验挂载 id**：按原文 §4.1 跑 `--dump-config`，**37 个 id 各 1 行**（**35 启用／2 停用**：`mnemon-strategy-general`、`-scoped` 包默认关）。
4. 启动时**不该**再出现 `patch: entry "…" not found`（本机 2026-11-16 已清掉全部 13 个失效 id／15 条失效 entry；换了宿主或装了别的插件仍可能有同类告警，无害）。

---

## 7. 与其它文件的关系

- [`DSH-插件安装清单.md`](DSH-插件安装清单.md)：**权威原文**（装什么、怎么装、怎么验；附录 C 是本目录的摘要，附录 D 是本机实装台账）。
- [../README.md](../README.md)：目录导读。
- 变更记录：本工作区 `log\<年-月>\<月-日>.md`；改前备份在 `DR\workspace-dr\02-DSH插件清单\`（并登记 `DR\workspace-dr\MANIFEST-<年>.md`）。
