# configs —— 设置快照

插件装好后，「设置」怎么一起复原。全部是**文本**（YAML / JSON），可以直接 diff、也可以按文件说明摘取。2026-12-22 按当前桌面 profile（DSH `0.3.0-rc.4`）刷新。

> 换行符：本目录现有 9 个文件：说明 `README.md` 为 CRLF；其余 8 件（6 个配置件＋2 个版本基线）全部保持 **LF**。宿主写出件按 LF 保存，Markdown／`.ps1` 的 CRLF 与它们不同，别整目录做 EOL 转换。

- 装什么、怎么装、怎么验 → [`../plugin-manifest/`](../plugin-manifest/README.md)
- 每个插件的配置位置与前置细节、门禁与选型原理 → [`../docs/plugin-configs.md`](../docs/plugin-configs.md)

> **不含任何凭据**：API key、账号 token、第三方 secret 都不在本目录（空串 `apiKey: ""` 只是占位，`apiKeyEnv: DEEPSEEK_API_KEY` 只是环境变量名）。`cost-meter` 只保留 `config` 设置与汇率缓存，剔除 `prices` 价格表与全部用量账目。新机器上重新登录、重新填 key。

## 文件

| 文件 | 放到哪 | 是什么 |
| --- | --- | --- |
| `cordis.patch.yml` | `<DSH_HOME>\profiles\<P>\cordis.patch.yml`（合并进顶层数组） | profile 用户层覆盖的**全量快照**：33 条顶层 entry／32 个有效 id（`univer` 重复覆盖一次）。含插件条目 **＋ 宿主自带条目**（界面／模型／权限等） |
| `cordis.patch.plugins-only.yml` | 同上 | **只含插件相关的 18 条**（17 个 id，`univer` 两条）：包含插件自有配置、启停开关与为插件服务的两个宿主条目（`web`、`agent-preset-registry`）。新机器／宿主版本不同时**推荐用这份** |
| `status-rotator.config.json` | `%DSH_HOME%\status-rotator\config.json` | 状态文案插件：字号 15、鲸尾动效、弹幕关、防重复 20、启用词库包 11 个、自定义包 `reverse-proxy`、`settingsVersion: 3`；本次与旧快照相同 |
| `billion-context.config.json` | `~\.config\billion-context\billion-context.json` | billion-context：`{"providers":{},"compress":{"maxContextLimit":"50%","nudgeGrowthTokens":70000},"dsh":{"contextTab":false}}`（本次新增压缩提醒增长阈值 `nudgeGrowthTokens: 70000`；只恢复界面/压缩阈值不等于恢复原生压缩，替换插件行为要卸载整个 bundle） |
| `cost-meter.config.json` | `%DSH_HOME%\storages\cost-meter\ledger.json` 的 **`config` 块** | 成本插件：人民币 ¥、`position: dock`、4 位小数、汇率自动、峰时 `[{1,4},{6,10}]` ＋ 节假日表、预算 `¥300/月`、`historyDays: 180`。2026-12-22 刷新：汇率缓存更新为 `exchangeRateDate: 2026-12-21`／`exchangeRate: 6.7042`／新的 `exchangeRateCheckedAt` 与 `fxRates`，并加入 `goQuota.useCliLogin: false`。**已剔除 `prices`**，只含设置与汇率缓存 |
| `whale-widget.json` | `%DSH_HOME%\.dshw-size.json`（原件名就叫 `.dshw-size.json`） | 鲸鱼挂件：`scale 1`、音效开／音量 0.4／音效组 duck、`usageMode: ledger`、气泡与按下动效开、回合成本提示、滚动间隔 10px、菜单按钮隐藏；本次仅更新 `updatedAt` |
| `install-snapshot.baseline.json` | 不落到 `<DSH_HOME>`；作为 `plugin-manifest/install.ps1` / `verify.ps1` 的 `-LockFile` 输入 | **现行已验证版本组**：2026-12-22 在 DSH `0.3.0-rc.4` 上以 `verify.ps1 -Profile desktop -TwinProfile -BootProbe` 验收现有 desktop 已装集合，21 个精确版本（19 核心＋已装可选 `dsh-boot-suite@2.16.20`、`dsh-purge-community@1.8.21`）对应 37 id；`-TwinProfile` 复用已装 `node_modules`，不是全新安装，不代表全新 profile 可复现。供显式 `-LockFile` 固定直接依赖，默认安装仍为 latest |
| `install-snapshot.baseline-2026-12-16.json` | 同上；仅供历史复核 | **历史 rc.2 实测归档**：2026-12-16 在独立测试 profile `0.3.0-rc.2` 上两阶段实测的 21 个精确版本（18 核心＋3 可选；当时先默认包含 copylee，后加 boot-suite／purge），原文保留。2026-12-22 的 rc.4 复验使用另行存在的 desktop 安装集合，未重装这份旧锁，也不把新结果算到旧版本上 |

> `cost-meter` 那份**不是独立配置文件**：设置写在账本 `ledger.json` 的 `config` 键里，而真实账本同时含全部用量与金额。只抄 `config` 里你认的键，**不要整份覆盖**。文件里的 `_说明` / `_来源` 是给人看的，拷的时候忽略。

## 三条路线

| 路线 | 内容 | 什么时候用 |
| --- | --- | --- |
| **A** | 整份 `cordis.patch.yml`（33 条） | 宿主版本相同，且要连界面（字号／主题／会话显示）、默认模型与推理档位、权限预设、语音转文字一起复原 |
| **B** | `cordis.patch.plugins-only.yml`（18 条／17 个 id） | **推荐**。只碰插件相关条目，宿主界面与模型设置保持新机器默认。快照内含为 `dsh-ops`／`dsh-free-search` 服务的宿主 entry，并非全是第三方插件 |
| **C** | 只搬四个插件自有配置文件（`status-rotator.config.json`／`billion-context.config.json`／`cost-meter.config.json`／`whale-widget.json`；`cordis.patch*` 不算在内） | 最保守；插件行为默认，只恢复那几个插件的偏好 |

B ＋ C 是最常见的组合。本机 DSH `0.3.0-rc.4` 的 `ui-cua` 是官方电脑操控配置，未收入 plugins-only；`dsh-skydive` 无独立覆盖条目，使用默认值。

### 恢复步骤（A/B 通用）

1. **先备份**目标 profile；配置快照不是整机回退点，更不会自动回滚包文件。
2. **合并**选中条目到你自己的顶层 YAML 数组，别把别人的完整 profile 整份覆盖过来。先在另一份 profile 试装时，用项目脚本并保留备份；不要直接覆盖正在运行的 desktop profile。
3. 保存 → 重启宿主 → 打开设置页逐项核对。YAML 中的 `!!js` 按宿主规则求值，不要随意删。

## 条目归属（B 路线 18 条）

| 条目 id | 归属与作用 |
| --- | --- |
| `better-sidebar` | `dsh-better-sidebar`：`agentOpenTools: false`、布局偏好 `clues.layout.browse/packs: true`、`activeSource: builtin.files`、8 项 `guideOrder` |
| `univer`（两条） | `dsh-univer-office`：一份覆盖关闭 `autoOpenLivePreview`／`conversationReviewCards`，一份显式 `disabled: false` |
| `prompt-enhance` | `dsh-prompt-enhance`：`maxOutputTokens: 8192` |
| `mnemon` | `dsh-mnemon`：工作区存储、全局用户画像、OpenAI 协议嵌入（本地端点、`apiKey` 空串）、`recallQuality.policy: strict-v1`、记忆视图条目等；配置含策略偏好，不包含记忆数据库 |
| `agent-preset-registry` | 宿主官方条目，供 `dsh-ops` 预设选择：`default: standard`、`selectedDefault: ops-ptc` |
| `mnemon-strategy-auto-capture`／`mnemon-strategy-light-context` | `dsh-mnemon`：包默认停用，这里显式 `disabled: false` 打开；`mnemon-strategy-general` 通过 `mnemon.config.memoryView` 引用，不在 B 的独立启用条目里 |
| `dsh-context` | `dsh-context`：`defaultPlacement: all`、`defaultOverviewRange: 30d` |
| `michengai-btw` | `@michengai/dsh-btw`：显式 `disabled: false` |
| `skills-manager` | `@michengai/dsh-skills-manager`：显式 `disabled: false` |
| `dsh-rewind-plugin` | `dsh-rewind-plugin`：`disabled: false`、`autoCleanupEnabled: true`、`autoCleanupMaxAgeDays: 15` |
| `web-search-free` | `dsh-free-search`：`provider: auto`、`keyStorage: credentials`（只存凭据提供方名称，非密钥）、搜索引擎顺序、缓存 TTL、平台列表、抓取偏好等；凭据本身不随快照迁移 |
| `web` | 宿主 `@deepseek-ai/dsh-web`：被搜索插件接管为 `searchProvider: ddg`、`fetchProvider: fs-quality-fetch` |
| `copylee-computer-use` | **可选件** `@copylee/dsh-computer-use`。本机未安装；保留的条目含 `accessMode: per-app`、`sessionMode: off`、`overlay: true`、`workMode: efficient`、`protectPasswords: true`、`cdpEnabled: true` 等。未安装时会报 `patch: entry "copylee-computer-use" not found`，不用就删除或安装可选件；不要与官方 CUA 同实例同时启用 |
| `bili-native`／`bili-compaction-gate` | `billion-context` 包内 patch 的两个挂载点，本机显式 `disabled: false`；gate 不能单独关闭，见 [`../docs/plugins.md`](../docs/plugins.md) 第 6 条 |
| `dsh-ops` | `dsh-ops@0.5.11`：单条 entry 集中管理工具面。`global` 开 Bash／动态工具并隐藏官方重复项；五个预设条目各带 spill 策略；`ops-ptc` 开批量指导；`download-guard` 与 `panel`／`tui` 关。完整键值见快照 |

其余 15 条只出现在 A（全量）：`ui-settings-account`、`ui-chat`、`ui-settings`、`ui-theme`、`ui-conversation`、`subagent`、`ui-settings-general`、`llm-pi-ai`、`agent-default-model`、`speech-to-text`、`locale`、`permission`、`pwsh-sandbox`、`web-search-deepseek`、`ui-cua`。它们是宿主官方条目，不属于本仓 19 个第三方核心包。

> 可选件 `dsh-purge-community`（[`optional/purge/`](../optional/purge/README.md)，默认不装）**不在这 18 条里**：它的注册覆盖随包分发，本机已装 `1.8.21`；实际用户配置在它的设置页或包内。本机安装不会自动往宿主 `app.asar` 应用补丁，面板中的应用是显式动作。

## 明确不要抄的东西

| 路径 | 为什么 |
| --- | --- |
| `%DSH_HOME%\.credentials.yaml` | 真凭据（API key、账号 token） |
| `%DSH_HOME%\storages\cost-meter\ledger.json` 全量 | 用量账目、价格表与配置混在一起；只按说明摘 `config` |
| `.mnemon\`（`mnemon.db`、`documents\`、`runtime\`） | 记忆内容属个人数据；换机器时重建空间 |
| `%DSH_HOME%\rewind-snapshots\` | 对话／文件回退快照，不是配置迁移材料 |
| `%DSH_HOME%\.dshw-usage.json`、`.dshw-turn.json` | 余额／用量历史与自增序号 |
| `%DSH_HOME%\sessions\`、`rewind-snapshots\`、插件日志 | 会话、操作与运行记录，不是可分发配置 |
| `%DSH_HOME%\status-rotator\bank.remote.json` | 词库包缓存，插件会自行下载 |
| 目标 profile 的 `pnpm-lock.yaml` | 本仓默认不锁版本；需可回放版本请用显式 `-LockFile` 与独立快照 |

## 装完怎么核

1. **数条目**：`cordis.patch.plugins-only.yml` 应有 **18** 个 `- id:`（17 个 id，`univer` 两次）；`cordis.patch.yml` 应有 **33** 个（32 个有效 id）。
2. **看设置页**：`prompt-enhance`、「状态文案」、免费搜索、`cost-meter`、`dsh-univer-office`、`mnemon`「记忆」卡片都该在。
3. **验挂载 id**：跑 `../plugin-manifest/verify.ps1`（先读脚本说明；真机探针会写数据），核心 **31 个 id 各恰好 1 行**（29 启用／2 停用；装了的可选件用 `-OptionalName` 逐个点名，不要用 `-IncludeOptional` 把未装 copylee 算进去）。本机 21 个第三方包的运行态见根 README；本仓脚本尚未在 rc.4 重跑，不把此核对写成探针通过。
4. `copylee-computer-use` 的 `not found` 在未装该可选件时属预期，删除该条或安装；其它 `patch: entry "…" not found` 要逐条查明，不要把配置缺口混同为无害。