# 各插件的配置与前置细节

> 装完一般不用动这些；只有想改行为、或某功能报错时才来查。**这里不含版本要求，也不含安装步骤**——
> 装什么／怎么装／怎么验见 [`../plugin-manifest/README.md`](../plugin-manifest/README.md) 与根 [`../README.md`](../README.md)，
> 故障现象见 [`troubleshooting.md`](troubleshooting.md)。

## 核心与可选插件配置

当前核心为 19 个包（`plugin-manifest/plugins.json`），2026-12-22 在 DSH `0.3.0-rc.4` 的运行快照上新增 `dsh-skydive@0.3.0`；`dsh-boot-suite`（2026-12-07 起）与 `@copylee/dsh-computer-use`（2026-12-16 起）是低风险可选件（默认不装），下表一并保留其配置说明。本机已装 boot-suite 与 purge，未装 copylee。`dsh-purge-community` 见「可选件」一节。

| 插件 | 配置位置 / 注意 |
|---|---|
| `dsh-whale-widget` | 读 `DEEPSEEK_API_KEY`（`%DSH_HOME%\.credentials.yaml`）；状态文件 `%DSH_HOME%\.dshw-*.json` 与 `whale-audio` / `whale-roles` / `whale-bubble-imgs` 目录 |
| `dshmarket` | GUI 左侧「插件」页的市场入口；安装源选择存在设置 `dsh.plugin-manager.install-registry`（可选「中国大陆镜像源」）；它装插件走热挂载（见下文「市场热挂载」） |
| `dsh-better-sidebar` | profile 里可设 `agentOpenTools`（本机 `false`）与 `guideOrder`（8 项，本机＝`files`／`terminal::new`／`git`／`dsh-context`／`browser::new`／`subagent`／`sidechat`／`dsh-mnemon:memory`）；客户端入口由包内 `cordis.patch.yml` 注入 |
| `dsh-context` | 面板 ＋ `/context` 命令；无需配置。挂载 id ＝ **`dsh-context`**（包内 `cordis.patch.yml` 声明的就是它；2026-10-28 复核确认，profile 的 `cordis.patch.yml` 里也有同名覆盖条目） |
| `dsh-prompt-enhance` | 无独立配置文件，设置页的 `prompt-enhance` 节（值落在 profile 的 `cordis.patch.yml`）；增强用**当前会话模型**，回退宿主的默认模型 ⇒ 需要可用的模型凭据。**单次增强输出上限 `maxOutputTokens` 默认 2048、范围 256–32768**：报「重写结果达到输出上限（maxOutputTokens）」就调大（常用 8192），改完**重启宿主**；若仍报同一错＝模型自身输出上限也在卡，改用 `provider` / `model` 成对覆盖；报超时就把 `timeoutMs`（默认 60000，上限 600000）调大 |
| `billion-context` | 配置 `~\.config\billion-context\billion-context.json`（本机快照：`maxContextLimit: "50%"`、`nudgeGrowthTokens: 70000`、`contextTab: false`）；日志/状态 `~\.local\state\billion-context\bili.log`；加载即起一个本地代理（管理台 `http://127.0.0.1:<port>/__bili/`，健康检查 `/__bili/health`）。当前 `0.1.219` **接管压缩并关闭宿主原生自动压缩与 `/compact`**：包内 patch 对 `compaction-basic` 设 `auto: false`、对 `command-compact` 设 `disabled: true`。`bili-compaction-gate` 始终开启、不能单独禁，否则预设永久 pending；要原生压缩应移除整个 bundle。仅在 profile 手动打开 `command-compact` 仍会被 wire guard 拒绝；旧记录里的 `BILI_NATIVE_DSH=0` 未在当前包中检出，不应作为恢复开关 |
| `@michengai/dsh-archive-manager` | 默认 `writeEveryEvents: 200` / `writeIntervalMs: 5000`；数据在 `%DSH_HOME%\storages\session_projcache_archive_manager_v2\` |
| `dsh-free-search` | 接管宿主 `web` 节（`searchProvider: ddg` ＋ **`fetchProvider: fs-quality-fetch`**，`ddg` 只是该插件 provider 的固定 id）；默认引擎 `bing`（`bingMarket: zh-CN`）；设置页可切引擎/填 key/测引擎，`/free-search-engine` 弹窗切换；`safeSearch: off｜moderate｜strict`；国内让 DDG 走代理要给 dsh 进程设 `NODE_USE_ENV_PROXY=1` ＋ `HTTPS_PROXY`；它的 `web_fetch` **无 SSRF 防护** |
| `dsh-univer-office` | **渲染前置见 [`troubleshooting.md`](troubleshooting.md)「真 Chrome 前置」**。可选配置：`browserExecutablePath`、`resourceCacheRoot`、三个超时（默认 120000）、`tools` / `skills`（默认 true）、`telemetry`（默认 true）；环境变量 `UNIVER_RENDER_BROWSER` / `UNIVER_RENDER_BROWSER_CACHE` / `PUPPETEER_DOWNLOAD_BASE_URL`。**两个客户端预览开关**（改完实时生效）：`autoOpenLivePreview`（默认 true，自动开实时预览浮窗）、`conversationReviewCards`（默认 true，每回合尾部审阅卡）——大文件会明显卡顿，建议都关（设置 → 插件 → `dsh-univer-office`；关掉后仍可在文件树里按需点开预览） |
| `dsh-status-rotator` | **首次安装要重启一次宿主**（之后热生效）。配置 `%DSH_HOME%\status-rotator\config.json`；设置入口「设置 → 状态文案」（词库包启停、自定义文案、轮换间隔、打字机速度、`labelSource`、随机权重、日夜渐变、鲸尾、弹幕与标题模板、`{elapsed}` / `{phase}` 等占位符） |
| `dsh-cost-meter` | 面板 ＋ 输入框上方配额条；账本 `%DSH_HOME%\storages\cost-meter\ledger.json`；余额/配额功能需要对应 provider 的凭据；峰时为 UTC 01:00–04:00 与 06:00–10:00，周末与中国法定节假日全天为谷时；价格可一键从官方文档同步 |
| `dsh-mnemon` | 配置写在 profile 的 `cordis.patch.yml` 的 `mnemon` 条目（见 [`../configs/README.md`](../configs/README.md)）。设置页另有「记忆」卡片。数据默认落在**当前工作区**的 `.mnemon\data\<空间>\mnemon.db`（`storageScope: workspace`；用户画像同理，除非把 `runtimeUserScope` 改成 `global`）；嵌入服务默认按 Ollama 协议找 `http://localhost:11434`——本机未装 Ollama ⇒ **目前只有关键词＋图谱召回、没有向量召回**，卡片显示「嵌入服务不可达」属正常读数。记忆数据**不随卸载自动删除** |
| `@michengai/dsh-btw` | 无独立配置文件。斜杠命令 `/btw <问题>`：**只回答、不执行工具**（不读新文件、不联网、不改代码），答案渲染在独立气泡里 |
| `dsh-ops` | **0.5.11 仍只挂 1 个 id：`dsh-ops`**，行为集中在同一条 entry 的 `config`。本机 `configs/cordis.patch.yml` 快照：`global` 开 `bash`、隐藏官方 `pwsh`／重复工具（`hidePwsh`／`hideOfficialTools`）并启用 `dynamicTools`；`minimal`／`standard`／`ptc`／`ops-ptc`／`cordis` 各自 `enabled: true`，均有 spill 保留 30 天／总预算 256 MiB／自动清理；`ops-ptc` 另开 `batchingGuidance` 与 `toolIndexFile: ops-tools.user.json`；`discovery`、`resultCache` 开，`panel`、`tui`、`download-guard` 关；`disk.retention` 关。旧的 `dsh-ops-shell`／`-file`／`-ptc` 等不再插 id，残留行只会报 `entry not found`。`dsh-ops@0.5.11` 支持 Windows/Linux x64 与 macOS arm64/x64，Windows 可选 Bash/PowerShell payload；工具面与 PTC SDK 可用 API 以当前安装版 `ops_load_sdk` 和 `ops_status` 为准，旧版 18 项清单及“仅 Windows”已过时 |
| `dsh-rewind-plugin` | 无独立配置文件。用户消息旁的 **↶ 回退** 按钮与 `/rewind`、`/undo`；回退只在会话日志里**追加标记**，从不删改；**文件备份落在 `%DSH_HOME%\rewind-snapshots\`**（本机实测存在） |
| `dsh-boot-suite` | 无独立配置文件，配置走设置页（值落 profile 的 `cordis.patch.yml` 同名条目）。两幕动画：默认档案暖白／鲸鱼娘扫描睁眼，2K／4K 可切；可导入自己的视频/图片、调三段转场、配音音色（11→6）与 5 种音效、聊天背景与循环视频；内置 iframe 启动模板「全景大肥鱼-含彩蛋版」。**更新前自动回滚**（旧版本留在插件目录）。素材是本地文件、**不进 `configs/` 快照**——换机器要重新导入。只在桌面 App 窗口显示 |
| `@changfenhuang/dsh-genui` | **没有配置项**（唯一配置项 `fenceFeedback` 只控制同回合围栏自修）。**表格长文本**：0.16 起 `table` 支持 `wrap`——长文本／长标识符／行内代码按列折行，**默认关闭**，在表格 spec 里按需打开即可，不必再整条停用（旧的「单元格跨列重叠只能停用插件」说法自 0.16 作废）。真要停用：GUI 左侧「插件」页关掉 `genui`，或在 profile 的 `cordis.patch.yml` 追加 `- id: genui` ＋ `disabled: true`（**别用卸载**，那会改 `dsh.profile.bundles`） |
| `@michengai/dsh-skills-manager` | 技能管理面板（挂载 id `skills-manager`）：按来源浏览 / 启停 / 查看正文 / 新建与导入（ZIP、技能文件夹、`SKILL.md`）/ GitHub 技能仓库；删除进回收站可恢复；复用 Codex / Claude Code / Copilot 等已有技能（启停不改其源文件） |
| `@copylee/dsh-computer-use` | 配置在本机 patch 的 `- id: copylee-computer-use`（`accessMode: per-app`／`sessionMode: off`／`overlay: true`／`hostWindow: pet`／`workMode: efficient`／`cdpEnabled: true` 等，见 [`../configs/README.md`](../configs/README.md)）。工具面：`computer`（截图／点击／输入／滚轮／缩放／`ui_action`）、`computer_batch`、`open_application`、`windows`、`ui_elements`、`clipboard`、`show_user`、`request_access`、`app_skill`、`switch_display`、`list_granted_applications`。**每个 App 先 `request_access` 授权**，未授权的输入会被拒；密码框不代输，用 `show_user` 交回本人；`browser` 通道靠 CDP（`cdpEnabled`）。操控时屏幕泛橙色光晕、按 Esc 暂停。必须跑在桌面版（Electron）宿主里——纯 CLI 的 `dsh web` 没有宿主可操控。**现行可选件**：宿主 0.3.0-rc.2 起已内置官方电脑操控插件，本插件不再是核心必需，仅按需安装，不要与官方插件在同一实例同时启用；未安装本插件时，配置快照里的 `- id: copylee-computer-use` 会报 `patch: entry not found`，删条或安装即可 |
| `dsh-unlag` | 无需在 profile 里额外配置——包内 patch 插 `- id: dsh-unlag`，并把宿主的 `hmr` entry 打开（`disabled: false`、`config.root: []`＝不额外 watch 目录）⇒ 挂载 id 计 **2 个**（`dsh-unlag`＋`hmr`）。窗口右上角一个刷新按钮，右键三行开关：**按下刷新时换掉插件代码**（默认开）／**重建界面**（默认开）／**Agent 可以自己刷新**（默认关）；配置项「改完文件自动刷新」默认关。日志在 `%DSH_HOME%\unlag-reload.log`。**只在桌面 App 窗口显示**（浏览器版没有）；缺插件时按钮旁提示「缺插件，重启应用后恢复」 |
| `dsh-skydive` | **新增核心件**，当前 `0.3.0` 在本机 profile 没有独立覆盖条目，使用包内默认。注册 `cua_flow` 工具与 `cua-flow` 技能；不是官方 CUA 的替代而是加速层，依赖宿主官方 `cua`／`cua_run_code` 与当前模型路由。默认预览，后台模式需显式指定，`drive` 每个动作需审批。macOS 26+ 的可选语音（`config.voice`）默认关闭；本插件适用限制见 [`plugins.md`](plugins.md) 第 19 条 |

### 可选件

上表中的 `dsh-boot-suite`（2026-12-07 起）、`@copylee/dsh-computer-use`（2026-12-16 起）属于低风险可选件（默认不装）；前者本机已装 `2.16.20` 并启用，后者未装。`dsh-purge-community`（5 个挂载 id）不在上表：它默认不装，配置与默认 patch 由包自带，装之前先读 [`../optional/purge/README.md`](../optional/purge/README.md)。本机已装 `1.8.21` 并启用，安装包声明兼容 rc.4；注册补丁／装载 shim 与“在宿主上实际应用补丁”是两回事，当前安装不自动应用宿主补丁、不自动重启；可在面板显式应用并有备份回滚。

### 只作历史备查（本机哪里都没装）

> 下面 3 个只装在旧的普通 profile（`0.2.0-rc.2`），那套 profile 已于 2026-10-29 删除。留在这里只为查旧配置时不被误导。

| 插件 | 配置位置 / 注意 |
|---|---|
| `@liustack/modlens` | 装后跑一次 `npx @liustack/modlens doctor`；需要免费的 Antigravity CLI，否则视觉工具会报「未配置 modlens 引擎」 |
| `@linxin666/dsh-client-ui-skill-explorer` | 技能中心面板；无额外配置。启停＝改写该技能 `SKILL.md` 的 frontmatter；删除进同级 `.trash\`（可恢复） |
| `@michengai/dsh-agency-agents` | 设置区里的专家/团队开关（专家默认全关）、自定义专家与团队；配置走 DSH 的 settings 服务，**描述符的命名空间必须等于 profile 里的 entry id `agency-agents`**；市场热装时 id 会变成 `mkt-agency-agents` ⇒ 设置区报「尚未注册」，重启即好（见下文「市场热挂载」）。专家 persona 在包内 `assets/agency-agents\`（英）与 `assets/agency-agents-zh\`（中） |

## 三条参考原理

### 兼容门禁

- 新版 DSH 会读每个插件 `package.json` 的 `peerDependencies`，与**宿主精确版本**比对；不满足就打印 `Plugin X@V is incompatible with dsh <版本>: peerDependencies {…}`，并在启动时**拒绝挂载**它（进程本身不报错，`--dump-config` 里 grep 不到它的挂载 id）。
- 判定要求带预发布语义（`includePrerelease`），否则预发布版宿主会**误报不满足**。
- 所以「宿主安装树里没有某个 `@deepseek-ai/dsh-client-*` 包名」**不能**证明插件运行时会缺依赖——只能在启动后看界面与日志。

### 市场热挂载

- 插件市场把新插件**热挂载**进正在运行的宿主，挂载 id 带 `mkt-` 前缀，写在该 profile 的 `.dsh-market\hot-*.yml` 里。
- 而设置服务是**用 entry id 当命名空间**的，插件自己只认包内 `cordis.patch.yml` 声明的正式 id ⇒ 两边对不上，设置区就报「尚未注册」。
- **重启宿主**后按正式 id 组装，市场还会自动清掉遗留的 `hot-*.yml`。
- 另一个次要现象：热挂载进来的工具不会出现在**已经开着**的会话里，重启后新开会话即可看到。

### 已淘汰与选型理由

- **已淘汰（不要装）**：`dsh-ppt`、`dsh-office-tools`、`@zhtx2026/dsh-pdf`、`@vectorize-io/hindsight-coding-agents`——试装后判定：在「编辑既有 Office 文件」上都不如 `dsh-univer-office`，且会白占每个请求的工具 schema。四个包在 npm 均未 deprecated，结论是**试装判据**而非上游弃用。
- **为什么是 `dsh-prompt-enhance`**：同类同名插件里，只有它在当时的两套宿主上都实测可挂载；另一版本被门禁拒挂。
- **`dsh-whale-widget` 的两个来源**：npm 包与 GitHub 源码都在维护，功能相同；选一个即可（都用最新版本）。
- **为什么换成 `@copylee/dsh-computer-use`**：原 `dsh-computer-use-win` 走官方 MCP 桥（工具名 `mcp__wincu__*`），已在 2026-12 前卸载；现用自带 Node＋PowerShell 后端、零外部依赖、带屏幕光晕／圈画／划禁区／示范的 `@copylee/dsh-computer-use`（`github.com/copylee711/dsh-computer-use`）。两者别同装——会抢同一块桌面。2026-12-16 起宿主 0.3.0-rc.2 已内置官方电脑操控插件，本第三方插件改为可选件（默认不装）；本机 desktop 当前未安装它，实际运行的是官方 CUA，上列权限与配置仅作按需安装参考。
- **为什么配置表保留 `dsh-boot-suite`**：它原先承接已卸载的 `dsh-deadline-guard`（工具调用超时预算）的位置；2026-12-07 起已移出核心清单、改为低风险可选件，本表保留其配置说明供按需安装时参考。
- **`dsh-purge-community` 的取舍**：见 [`../optional/purge/README.md`](../optional/purge/README.md)——清洗／演练类高风险插件，显式启用与应用时才可能改写宿主提示词、规则或补丁文件，覆盖可能让审批门与文件策略偏离官方。当前本机已是 `1.8.21` 且可用，安装不自动应用宿主补丁、不自动重启；宿主升级后按实际版本重验并核对备份，不能把旧记录中的“必然要重装／必然已改写”当作现状，也不因此降低风险等级。

## 来源

> 本页部分内容初次整理自 2026-12-03 的 `configs/DSH-插件安装清单.md` 附录 A／B（该文件已于 2026-12-06 删除，正文在 Git 历史与工作区回收站里可查）；2026-12-22 依据已安装版本元数据、包内说明与刷新后的配置快照更新核心计数、billion 压缩行为、dsh-ops 现状并补入 skydive，未把旧权限扫描扩写为新版本审计。
