# 插件详解

核心 19 个包、31 个挂载 id（另 3 个可选件，见文末可选件一节）。2026-12-22 的当前运行快照为 DSH `0.3.0-rc.4`，新增第 19 条 `dsh-skydive@0.3.0`；本页是清单说明，历史实测与现行运行态的区分见 [`compat.md`](compat.md)。逐条给出：挂载 id（**验收时要比对的字符串**）、用途、上游、以及换机器时容易踩的点。

- 包名清单（纯文本、一行一个）见仓库根 [`插件名单.md`](../插件名单.md)。
- 机器可读版本见 [`../plugin-manifest/plugins.json`](../plugin-manifest/plugins.json)；每个包的权限元数据（`packages[].permissions`）也在其中：原 18 包多数来自 2026-12-15 静态源码扫描，`dsh-skydive@0.3.0` 为 2026-12-22 单独静态扫描，其余升级版本没有全部重扫；标签不是运行期沙箱结论。
- 安装与验收步骤见 [`../plugin-manifest/README.md`](../plugin-manifest/README.md)。

## 总览

| # | 包 | 挂载 id | 分类 |
| --- | --- | --- | --- |
| 1 | `dsh-whale-widget` | `dsh-whale-widget` | 界面 |
| 2 | `dshmarket` | `dsh-market` | 管理 |
| 3 | `dsh-better-sidebar` | `better-sidebar` | 界面 |
| 4 | `dsh-context` | `dsh-context` | 上下文 |
| 5 | `dsh-prompt-enhance` | `prompt-enhance` | 工作流 |
| 6 | `billion-context` | `bili-native`、`bili-compaction-gate` | 上下文 |
| 7 | `@michengai/dsh-archive-manager` | `ui-workspace-archive-manager` | 会话 |
| 8 | `dsh-free-search` | `web-search-free` | 搜索 |
| 9 | `dsh-univer-office` | `univer` | 文档 |
| 10 | `dsh-status-rotator` | `status-rotator` | 界面 |
| 11 | `dsh-cost-meter` | `cost-meter` | 成本 |
| 12 | `dsh-mnemon` | `mnemon-bundle` 等 11 条 | 记忆 |
| 13 | `@michengai/dsh-btw` | `michengai-btw` | 工作流 |
| 14 | `dsh-ops` | `dsh-ops` | 工具面 |
| 15 | `dsh-rewind-plugin` | `dsh-rewind-plugin` | 工作流 |
| 16 | `@changfenhuang/dsh-genui` | `genui` | 界面 |
| 17 | `@michengai/dsh-skills-manager` | `skills-manager` | 管理 |
| 18 | `dsh-unlag` | `dsh-unlag`、`hmr` | 界面 |
| 19 | `dsh-skydive` | `cua-flow` | 桌面操控加速 |

> 当前可选件共三件（均不在核心清单）：`dsh-boot-suite`（2026-12-07 起，低风险）、`@copylee/dsh-computer-use`（2026-12-16 起，低风险；官方 0.3.0-rc.2 已内置电脑操控，第三方插件仅按需安装）与 `dsh-purge-community`（高风险），见文末可选件一节。本机当前已安装 boot-suite 与 purge，未安装 copylee。

## 逐条

### 1 · `dsh-whale-widget` — 余额小鲸鱼挂件

- 挂载 id：`dsh-whale-widget`
- 用途：输入框上方的余额挂件（余额、今日用量、峰谷定价、自定义泡泡与音效）
- 上游：npm；`github.com/MeteorNOX/DeepSeek-Balance-Whale-Widget`
- 备注：也可用 `github:MeteorNOX/DeepSeek-Balance-Whale-Widget` 安装（走 codeload，不走 registry）；状态文件在 `%DSH_HOME%\.dshw-*.json`，音效与气泡资源在 `whale-audio` / `whale-roles` / `whale-bubble-imgs` 目录

### 2 · `dshmarket` — 插件市场

- 挂载 id：`dsh-market`
- 用途：插件市场 GUI（浏览／安装／升级）
- 上游：npm；`github.com/dsh-market/dsh-market`
- 备注：从市场装的插件是热挂载，会带 `mkt-` 临时 id；带设置页的会先报「设置区尚未注册」，重启宿主即正常

### 3 · `dsh-better-sidebar` — 侧边栏增强

- 挂载 id：`better-sidebar`
- 用途：侧边栏工具分组、指南顺序、git / 子代理 / 旁问入口
- 上游：npm；`github.com/omdsh-dev/DSH-better-sidebar`
- 兼容性：0.2.3-alpha.4 起宿主移除了 `@deepseek-ai/dsh-session` 的 `./surface` 导出，本插件 import 失败（`0.33.0`／`0.34.0-alpha.3` 均如此），详见 [`troubleshooting.md`](troubleshooting.md) 与 [`compat-0.2.3-alpha.4.md`](compat-0.2.3-alpha.4.md)

### 4 · `dsh-context` — 上下文占用面板

- 挂载 id：`dsh-context`
- 用途：上下文占用可视化 + `/context` 命令
- 上游：npm；`github.com/bowenliang123/dsh-context`

### 5 · `dsh-prompt-enhance` — 提示词增强

- 挂载 id：`prompt-enhance`
- 用途：把草稿改写成更完整的提示词；用**当前会话模型**，回退宿主默认模型
- 上游：npm；`github.com/rongxingda/dsh-prompt-enhance`
- 备注：`maxOutputTokens` 默认 2048、范围 256–32768；报「重写结果达到输出上限」就调到 8192 并**重启宿主**；仍报同一错说明模型自身上限也在卡，改用 `provider` / `model` 成对覆盖；超时调 `timeoutMs`（默认 60000，上限 600000）

### 6 · `billion-context` — 上下文管理与压缩

- 挂载 id：`bili-native`、`bili-compaction-gate`（**两条**）
- 用途：接管上下文压缩；当前 `0.1.219` 同时关闭 DSH 原生自动压缩与手动 `/compact`（包内 patch 为 `compaction-basic` 设 `auto: false`，并对 `command-compact` 设 `disabled: true`）。`/compact` 仍会驱动同一套宿主侧压缩，billion 接管的 lane 上会失败
- 上游：npm；`github.com/ranxianglei/billion-context`
- 备注：第 2 个 id `bili-compaction-gate` 由包内 `dsh.bundle.patch.yml` 插入，**始终开启、不可单独停用**，否则压缩预设永久 pending；不要只卸 gate，要取回原生压缩应移除整个 bundle。仅在 profile 把 `command-compact` 设 `disabled: false` 不能恢复手动压缩，调用仍被 wire guard 拒绝。旧资料里的 `BILI_NATIVE_DSH=0` 开关未在上游当前包中找到，不要依赖。配置文件在 `~\.config\billion-context\billion-context.json`

### 7 · `@michengai/dsh-archive-manager` — 会话归档

- 挂载 id：`ui-workspace-archive-manager`
- 用途：会话归档管理
- 上游：npm；`github.com/MichengAI/dsh-archive-manager`
- 备注：默认 `writeEveryEvents: 200` / `writeIntervalMs: 5000`；数据在 `%DSH_HOME%\storages\session_projcache_archive_manager_v2\`

### 8 · `dsh-free-search` — 免 API key 搜索

- 挂载 id：`web-search-free`
- 用途：免 API key 的搜索 provider，接管宿主 `web` 节（`searchProvider: ddg`、`fetchProvider: fs-quality-fetch`）
- 上游：npm；`github.com/DDDMUC/dsh-free-search`
- 安全注意：它的 `web_fetch` 对 URL 不做内网／元数据地址拦截（上游行为，本仓不含其源码）。别把不可信的目标交给它抓，也别在能访问内网或云元数据的机器上跑不可信的抓取任务。

### 9 · `dsh-univer-office` — Office / Univer

- 挂载 id：`univer`
- 用途：Office / Univer 文档读写、截图、打印 PDF
- 上游：npm；`github.com/dream-num/dsh-univer-office`
- 备注：**必须有真 Chrome/Chromium**，否则截图与 PDF 必失败（`Code: 0`）；引擎二进制约 226 MB，建议最后装

### 10 · `dsh-status-rotator` — 状态栏文案轮换

- 挂载 id：`status-rotator`
- 用途：状态栏文案按词库轮换
- 上游：npm；`github.com/01Virex/dsh-status-rotator`
- 备注：**首次装完必须重启宿主一次**；配置在 `%DSH_HOME%\status-rotator\config.json`

### 11 · `dsh-cost-meter` — 成本统计

- 挂载 id：`cost-meter`
- 用途：成本统计面板与配额条
- 上游：npm；`github.com/Han-1413141/dsh-cost-meter`
- 备注：设置写在账本 `%DSH_HOME%\storages\cost-meter\ledger.json` 的 `config` 块里，**别整份覆盖**（里面还有全部用量账目）

### 12 · `dsh-mnemon` — 分层记忆

- 挂载 id（11 条）：`mnemon-bundle`、`mnemon`、`mnemon-source-runtime`、`mnemon-source-documents`、`mnemon-source-memory-spaces`、`mnemon-source-skills`、`mnemon-strategy-default-three-tier`、`mnemon-strategy-general`、`mnemon-strategy-auto-capture`、`mnemon-strategy-light-context`、`mnemon-strategy-scoped`
- 用途：运行时记忆／项目档案／记忆空间三层
- 上游：npm；`github.com/omdsh-dev/dsh-mnemon`
- 备注：`mnemon-strategy-general` 与 `mnemon-strategy-scoped` **默认停用**但仍留在树里（所以 31 个 id 里含这 2 个）；记忆内容属个人数据，换机器不要拷 DB

### 13 · `@michengai/dsh-btw` — 一次性旁问

- 挂载 id：`michengai-btw`
- 用途：`/btw <问题>` 基于当前上下文作答，独立气泡、**不执行工具**
- 上游：npm；`github.com/MichengAI/dsh-btw`

### 14 · `dsh-ops` — 高速读写与检索工具面

- 挂载 id：`dsh-ops`（**只 1 条**）
- 用途：跨平台 Bash / PowerShell 7 与 Rust 高速读写检索工具面（`dsh-ops@0.5.11` 支持 Windows x64、Linux x64、macOS arm64/x64；Windows 下 Bash/PowerShell payload 仍是可选集成）
- 上游：npm；`github.com/T-Auto/dsh-ops`
- 备注：0.5.4 起不再按 mode 拆 id，`presets` / `discovery` / `resultCache` / `panel` / `tui` / `disk` 全是这一条 entry 的 `config` 开关；profile 里残留旧 `dsh-ops-*` 行只会打 `not found`（无害）。`0.5.11` 修复 DSH 0.3.0-rc.4 下的兼容与加载问题；2026-12-22 已在现有 desktop 已装集合的真实孪生 `verify.ps1 -TwinProfile -BootProbe` 中随 21 包加载通过，不是全新安装或完整安全复审。

### 15 · `dsh-rewind-plugin` — 对话回退

- 挂载 id：`dsh-rewind-plugin`
- 用途：同窗口对话回退（↶ / `/rewind` / `/undo`）
- 上游：npm；`github.com/SiriLee/dsh-rewind`

### 16 · `@changfenhuang/dsh-genui` — 生成式 UI

- 挂载 id：`genui`
- 用途：`dsh-ui` 围栏渲染表格／图表／表单／mermaid／3D
- 上游：npm；`github.com/omdsh-dev/dsh-genui`

### 17 · `@michengai/dsh-skills-manager` — 技能管理面板

- 挂载 id：`skills-manager`
- 用途：技能浏览与管理面板
- 上游：npm；`github.com/MichengAI/dsh-skills-manager`

### 18 · `dsh-unlag` — 桌面端刷新

- 挂载 id：`dsh-unlag`、`hmr`
- 用途：桌面端刷新按钮
- 上游：npm；`github.com/regrevia/dsh-unlag`
- 备注：`hmr` 是宿主 entry，由包内 patch 打开 `disabled: false`；只在桌面 App 窗口显示

### 19 · `dsh-skydive` — 电脑操作加速

- 挂载 id：`cua-flow`（**只 1 条**）
- 用途：在宿主官方 CUA 之上提供 `cua_flow` 的 `apply` / `task` / `act` / `observe` / `watch` / `windows` / `apps` / `status` / `history` / `stop` 等流式指令与批量动作；默认预览，后台模式要显式指定，`drive` 每步动作要审批
- 上游：npm；`github.com/howtomakeaname/dsh-skydive`；本机静态核对版本 `0.3.0`
- 依赖与权限（2026-12-22 静态扫描，不是运行期沙箱结论）：不是官方 CUA 的替代，使用宿主 `ctx.tools.execute` 调用官方 CUA，并在 `task` 规划时走宿主 LLM 路由，向用户提问时走宿主审批服务；插件元数据无运行时 npm 依赖，`permissions` 记录 `fs: home/temp`、`exec: process-spawn`、`credentials: host-llm`；子进程只出现在默认关闭的 macOS 26+ 可选语音功能（`swiftc` / `codesign` 与本地 helper）。桌面控制是间接的高权限能力，可操作其他应用与敏感界面；按需授权、优先预览
- 许可证与使用限制：包元数据没有 `license` 字段；上游 README 声明仅供研究学习、不得商业用途（第三方组件仍受各自许可约束）。本仓只记来源与审计结论，不重新分发

## 可选件（默认不装）

可选件不进 `mountIds[]`、默认不装，按代价分两类：低风险（`risk: low`，不改宿主指令层与宿主文件，但源码未审计）与高风险（`risk: high`，会改宿主指令层）。

### 低风险 · `dsh-boot-suite` — 开机动画

- 挂载 id：`dsh-boot-suite`
- 用途：开机动画与启动模板（两幕动画、聊天背景、iframe 启动模板）
- 上游：npm；`github.com/LeeRolling/dsh-boot-suite`
- 备注：只在桌面 App 窗口显示；**不改任何宿主文件**，装不装只看观感；安装走 [`optional/boot-suite/install.ps1`](../optional/boot-suite/install.ps1)

### 低风险 · `@copylee/dsh-computer-use` — 第三方电脑操控（可选）

- 挂载 id：`copylee-computer-use`
- 用途：`computer` / `computer_batch` / `windows` / `ui_elements` / `show_user` / `clipboard` 工具
- 上游：npm；`github.com/copylee711/dsh-computer-use`
- 备注：Windows x64、需 Electron 宿主。宿主 0.3.0-rc.2 起已内置官方电脑操控插件，本插件不再是核心必需，仅按需安装，且不要与官方插件在同一实例同时启用；不改宿主指令层与宿主文件，但桌面键鼠／窗口／剪贴板控制属于高权限能力（源码未审计）；常用配置 `accessMode: per-app`／`sessionMode: off`／`overlay: true`／`workMode: efficient`／`protectPasswords: true`（见 [`plugin-configs.md`](plugin-configs.md)）。安装走 [`optional/computer-use/install.ps1`](../optional/computer-use/install.ps1)

### 有风险 · `dsh-purge-community` — 提示词清洗与演练台

- 挂载 id（5 条）：`dsh-purge`、`dsh-purge-redteam`、`dsh-purge-presets`、`dsh-purge-redteam-store`、`dsh-purge-redteam-ui`
- 用途：提示词／规则清洗与管理、演练台、unrestricted agent 预设
- 上游：GitHub Release tarball；`github.com/kingcharleslzy-ai/dsh-purge`
- 备注：**不在 npm**（`dsh-purge` 这个 npm 名只是 `0.0.0-stage` 占位）；装法是 Release tarball 或 `github:kingcharleslzy-ai/dsh-purge`；会把旧红队包的 5 个 id 置 `disabled`。当前本机 `1.8.21` 声明兼容 DSH 0.3.0-rc.4，安装只写入 profile 依赖、不自动应用宿主补丁也不自动重启；可在面板显式应用补丁并走备份/回滚。是否要补丁仍取决于所选功能与宿主版本，不能把旧版的“每次升级必重装”当成现行必然行为，也不因此解除风险门
- 风险与免责：装前必读 [`optional/purge/README.md`](../optional/purge/README.md)（法律风险、安装风险、声明）；安装走 `optional/purge/install.ps1 -IAcceptRisk`

## 不要装：这 7 个官方包别用 `dsh plugin add`

名单（全部带 scope，缺 scope 的名字在 npm 上不存在）：

`@deepseek-ai/dsh-base`、`@deepseek-ai/dsh-web-app`、`@deepseek-ai/dsh-experimental-voice-input-bundle`、`@deepseek-ai/dsh-experimental-session-titles-bundle`、`@deepseek-ai/dsh-experimental-terminal-bundle`、`@deepseek-ai/dsh-experimental-cot-translation-bundle`、`@deepseek-ai/dsh-experimental-session-search`

这三条理由都实测过（2026-12-05 查宿主 `0.2.2-rc.5` 与 npm）：

1. **npm 的 `latest` 标签是上一代，`next` 才是本代。** `@deepseek-ai/dsh-base` 与 `dsh-web-app` 的 `dist-tags.latest` 停在 `0.0.1-rc.1`（2026-08-10 发布），`dsh-experimental-terminal-bundle` 停在 `0.2.1-alpha.2`；与本机宿主同代的是 `next` 标签上的 `0.2.2-rc.5`。而本仓规则是「只写包名、不写版本」，npm 解析的正是那个过期的 `latest`——装进去就是两代前的核心包顶在 profile 上。
2. **前三个在插件管理器里是隐藏项。** `@deepseek-ai/dsh-base`、`dsh-web-app`、`dsh-experimental-terminal-bundle` 属宿主的 `HIDDEN_BUNDLES`：管理页面不给入口，装上之后也不能从界面停用或卸载，只能手改 `cordis.yml` 收拾。
3. **后四个本来就该从管理器装。** `voice-input`、`session-titles`、`cot-translation`、`session-search` 在宿主的 `EXTENSION_BUNDLES`／`MORE_BUNDLES` 里（并带 Experimental 标记）：要就打开插件管理器 → 更多 → 勾选，版本由宿主自己对齐，绕开命令行那个 `latest` 陷阱，装完重启。

一句话：这 7 个不是「不能要」，是「不能用 `dsh plugin add` 要」。

## 已淘汰

`dsh-ppt`、`dsh-office-tools`、`@zhtx2026/dsh-pdf`、`@vectorize-io/hindsight-coding-agents`。

淘汰不是「坏了」——2026-12-05 查，四个都还在 npm 正常发布且无一 `deprecated`：`dsh-ppt` 1.1.5（12-03）、`dsh-office-tools` 1.0.9（11-30）、`@zhtx2026/dsh-pdf` 0.1.1（仅此一版）、hindsight 0.9.1（12-01）。淘汰的是「多余」：前三个在**编辑既有 Office 文件**上都不如第 9 条 `dsh-univer-office`；`@vectorize-io/hindsight-coding-agents` 是长期记忆类，与第 12 条 `dsh-mnemon` 能力重叠。而且每个都会白占一次请求的工具 schema——装四个用不上一个，每次对话都在付费。

判据与选型理由见 [`plugin-configs.md`](plugin-configs.md)「已淘汰与选型理由」。将来若 `dsh-univer-office` 停止维护，这四条候选要重新试一遍，结论不是永久有效。

## 版本策略

**不锁版本**：安装命令只写包名不写版本，让 `dsh plugin add` 按当前宿主解析到最新发布版；本文出现的版本号都是写作基线，不是安装条件。

三个必须知道的例外：

- **官方 `@deepseek-ai/*` 包例外**：它们的 `latest` 标签可能滞后一整代（见上一节），正确版本在 `next` 上，所以这一族不进命令行安装流程。
- **不在 npm 的包（可选件）**：`dsh-purge-community` 走 GitHub Release 的 tarball 或 `github:kingcharleslzy-ai/dsh-purge`，没有 registry 版本可解析。
- **升级宿主之后要重验**：跑 [`plugin-manifest/verify.ps1`](../plugin-manifest/verify.ps1)，出现 `incompatible with` 就是版本失配；按报错里的包名单个补 `dsh plugin add <name>@<version>` 钉住，别整批降级。

反过来，`dsh plugin add` 成功不等于挂上了——宿主对不兼容的 patch 有静默拒挂的门禁，认挂载 id、不认退出码（`verify.ps1` 就是这么判的）。