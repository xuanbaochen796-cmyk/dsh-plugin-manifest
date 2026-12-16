# configs —— 设置快照

插件装好之后，「设置」怎么一起复原。全部是**文本**（YAML / JSON），可以直接 diff、可以直接贴。

> 换行符：本目录共 7 个文件（6 个配置件＋1 个已验证基线），全部保持 **LF**。其中 5 个 `.yml`／`.json` 是宿主自己写出来的，`cordis.patch.plugins-only.yml` 是从全量摘出的同源快照，`install-snapshot.baseline.json` 是版本基线，与仓库里 Markdown、`.ps1` 的 CRLF 不同。这是有意为之，别做 EOL 转换，配置文件贴回 `<DSH_HOME>` 时也不用转。

- 装什么、怎么装、怎么验 → [`../plugin-manifest/`](../plugin-manifest/README.md)
- 每个插件的配置位置与前置细节、门禁与选型原理 → [`../docs/plugin-configs.md`](../docs/plugin-configs.md)

> **不含任何凭据**：API key、账号 token、第三方 secret 都不在本目录（空串 `apiKey: ""` 只是占位，`apiKeyEnv: DEEPSEEK_API_KEY` 只是环境变量名）。新机器上重新登录、重新填 key。

## 文件

| 文件 | 放到哪 | 是什么 |
| --- | --- | --- |
| `cordis.patch.yml` | `<DSH_HOME>\profiles\<P>\cordis.patch.yml`（覆盖／合并） | profile 用户层覆盖的**全量快照**：29 条顶层 entry／28 个有效 id（`univer` 被重复覆盖一次）。含插件条目 **＋ 宿主自带条目**（界面／模型／权限等） |
| `cordis.patch.plugins-only.yml` | 同上（追加到顶层数组） | **只含插件相关的 14 条**（13 个 id，`univer` 两条）。新机器／宿主版本不同时**推荐用这份** |
| `status-rotator.config.json` | `%DSH_HOME%\status-rotator\config.json` | 状态文案插件：字号 15、鲸尾动效、弹幕关、防重复 20、启用词库包 11 个、自定义包 `reverse-proxy`、`settingsVersion: 3` |
| `billion-context.config.json` | `~\.config\billion-context\billion-context.json` | billion-context：`{"providers":{},"compress":{"maxContextLimit":"50%"},"dsh":{"contextTab":false}}`（压缩提醒阈值 `maxContextLimit: "50%"`、隐藏上下文标签页 `contextTab: false`） |
| `cost-meter.config.json` | `%DSH_HOME%\storages\cost-meter\ledger.json` 的 **`config` 块** | 成本插件：人民币 ¥、`position: dock`、4 位小数、汇率自动、峰时 `[{1,4},{6,10}]` ＋ 节假日表、预算 `¥300/月`、`historyDays: 180`。**已剔除 `prices` 价格表**（插件内置且会自行同步） |
| `whale-widget.json` | `%DSH_HOME%\.dshw-size.json`（原件名就叫 `.dshw-size.json`） | 鲸鱼挂件：`scale 1`、音效开／音量 0.4／音效组 duck、`usageMode: ledger`、气泡与按下动效开、回合成本提示、滚动间隔 10px、菜单按钮隐藏 |
| `install-snapshot.baseline.json` | 不落到 `<DSH_HOME>`；作为 `plugin-manifest/install.ps1` / `verify.ps1` 的 `-LockFile` 输入 | **已验证版本组**：2026-12-16 在独立测试 profile `0.3.0-rc.2` 上两阶段实测的 21 个精确版本（先默认 19 包含 copylee；再加 boot-suite／purge 两个可选件成全量 21 包；按最终清单归类为核心 18＋可选 3）；`optionalPackages` 另列可选件。它不是设置快照，默认安装仍是 latest |

> `cost-meter` 那份**不是独立配置文件**：设置写在账本 `ledger.json` 的 `config` 键里，而那份账本同时含全部用量与金额（本机约 3.2 MB）。只抄 `config` 里你认的键，**不要整份覆盖**。文件里的 `_说明` / `_来源` 是给人看的，拷的时候忽略。

## 三条路线

| 路线 | 内容 | 什么时候用 |
| --- | --- | --- |
| **A** | 整份 `cordis.patch.yml`（29 条） | 宿主版本相同，且要连界面（字号／主题／会话显示）、默认模型与推理档位、权限预设、语音转文字一起复原 |
| **B** | `cordis.patch.plugins-only.yml`（14 条／13 个 id） | **推荐**。只碰插件相关条目，宿主自带设置保持新机器默认 |
| **C** | 只搬四个插件自有配置文件（`status-rotator.config.json`／`billion-context.config.json`／`cost-meter.config.json`／`whale-widget.json`；`cordis.patch*` 不算在内） | 最保守；插件行为默认，只恢复那几个插件的偏好 |

B ＋ C 是最常见的组合。

### 粘贴步骤（A/B 通用）

1. **先备份**目标：把现有 `<DSH_HOME>\profiles\<P>\cordis.patch.yml` 复制一份到仓外，改坏了能马上回退。
2. 用文本编辑器把选中的条目**合并进顶层 YAML 数组**（不要嵌套到别的条目里）。**顺序不影响生效**。
3. 保存 → **重启宿主** → 打开设置页逐项核对。

> `cordis.patch.yml` 里的 `!!js` 表达式（例如 `disabled: !!js …`）会按宿主代码求值，属于正常语法，不要删。

## 14 条插件条目是谁的

| 条目 id | 归属 |
| --- | --- |
| `better-sidebar` | `dsh-better-sidebar`（`agentOpenTools: false` ＋ 8 项 `guideOrder`） |
| `univer` | `dsh-univer-office`（两个预览开关都 `false`） |
| `prompt-enhance` | `dsh-prompt-enhance`（`maxOutputTokens: 8192`） |
| `mnemon` | `dsh-mnemon`（`storageScope: workspace`、`runtimeUserScope: global`、嵌入走 OpenAI 协议但 `apiKey` 为空串、`recallQuality: strict-v1`） |
| `mnemon-strategy-auto-capture`／`mnemon-strategy-light-context` | `dsh-mnemon` 的记忆策略（包默认停用，这里显式 `disabled: false` 打开） |
| `dsh-context` | `dsh-context`（`defaultOverviewRange: 30d`） |
| `michengai-btw` | `@michengai/dsh-btw`（`disabled: false` ＝ 显式启用） |
| `copylee-computer-use` | `@copylee/dsh-computer-use`（`accessMode: per-app`／`sessionMode: off`／`overlay: true`／`hostWindow: pet`／`workMode: efficient`／`cdpEnabled: true`）。**可选件**：宿主 0.3.0-rc.2 起已内置官方电脑操控插件；未安装本插件时这条配置会报 `patch: entry "copylee-computer-use" not found`，删条或安装可选件 |
| `skills-manager` | `@michengai/dsh-skills-manager`（`disabled: false`） |
| `dsh-rewind-plugin` | `dsh-rewind-plugin`（`disabled: false`） |
| `agent-preset-registry` | 宿主自带 entry，被 `dsh-ops` 的预设用（`default: standard`／`selectedDefault: ops-ptc`） |
| `web` | 宿主自带 entry，被 `dsh-free-search` 用（`searchProvider: ddg`／`fetchProvider: fs-quality-fetch`） |

其余 15 条是宿主自带 entry（`ui-settings-account`／`ui-chat`／`ui-settings`／`ui-theme`／`ui-conversation`／`subagent`／`ui-settings-general`／`llm-pi-ai`／`agent-default-model`／`speech-to-text`／`locale`／`permission`／`pwsh-sandbox`／`web-search-deepseek`，加 `univer` 的重复覆盖 1 条），只在路线 A 里出现。

> 可选件 `dsh-purge-community`（[`optional/purge/`](../optional/purge/README.md)，默认不装）**不在这 14 条里**：它的配置全在包内 `cordis.patch.yml`，装上插件就带默认值；要改去它的设置页或包内那份。`copylee-computer-use` 还在快照里（14 条之一），但它已是可选件：没装时删掉该条或安装 `optional/computer-use`。

## 明确不要抄的东西

| 路径 | 为什么 |
| --- | --- |
| `%DSH_HOME%\.credentials.yaml` | 真凭据（API key、账号 token） |
| `%DSH_HOME%\storages\cost-meter\ledger.json` 全量 | 用量账目 ＋ 数十万字节价格表；只抄 `config` 键 |
| `.mnemon\`（`mnemon.db`、`documents\`、`runtime\`） | 记忆内容属个人数据；要搬记忆就在新机器重建空间 |
| `%DSH_HOME%\rewind-snapshots\` | 临时回退快照，装完重启即有 |
| `%DSH_HOME%\.dshw-usage.json`、`.dshw-turn.json` | 余额／用量历史与自增序号 |
| `%DSH_HOME%\sessions\` | 会话记录 |
| `%DSH_HOME%\status-rotator\bank.remote.json` | 词库包缓存（约 100 KB），插件会自己下载 |
| 目标 profile 的 `pnpm-lock.yaml` | 不锁版本：新机器当场解析更好 |

## 装完怎么核

1. **数条目**：`cordis.patch.plugins-only.yml` 应有 **14** 个 `- id:`（13 个 id），`cordis.patch.yml` 应有 **29** 个。
2. **看设置页**：`prompt-enhance`、「状态文案」、免费搜索、`cost-meter`、`dsh-univer-office`、`mnemon`「记忆」卡片都该在。
3. **验挂载 id**：跑 `../plugin-manifest/verify.ps1`，**30 个 id 各 1 行**（28 启用／2 停用；装了可选件加 `-IncludeOptional`，可选 3 条共 7 个 id）。
4. 启动时**不该**再出现 `patch: entry "…" not found`（本机已清掉全部 13 个失效 id／15 条失效 entry）。