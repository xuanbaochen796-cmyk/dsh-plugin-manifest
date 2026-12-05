# DSH 插件安装清单（自足版：只拿这一份文件就能装完并自验）

> **这份文件是什么**：在一台**新设备**或**新的 DSH 会话**里，照着它就能把本机在用的 **21 个 DSH 插件**装完、装对、验过。**不需要任何其它文档，也不需要历史记忆或对话上下文。**
> **本文件夹＝一整套自足安装包**（转发／搬机器只要拷这一个文件夹）：① **本文件**＝装什么／怎么装／怎么验；② 同目录的**设置快照**＝patch 覆盖 ＋ 4 个插件自有配置文件，全是文本、**不含任何凭据**，怎么搬看 [README.md](README.md)；③ 上层的 [../README.md](../README.md)＝`02-DSH插件清单` 目录的导读（历史口径、台账，可选看）。
> **最后一次按现状整理**：**2026-12-03** —— 以本机桌面版 profile（`%USERPROFILE%\.dsh\profiles\desktop`）的实测为唯一依据，宿主 **`0.2.2-rc.5`**；本机**现在只有这一套 profile**（旧的普通 profile `0.2.0-rc.2` 已于 2026-10-29 删除，只剩存档备份）。本轮：清单 **20 → 21 条**（第 16 条由 `dsh-deadline-guard` 换成 **`dsh-boot-suite`**〔开机动画〕，`dsh-deadline-guard` 已卸载；第 19 条 `dsh-computer-use-win` 换成 **`@copylee/dsh-computer-use`**；新增第 21 条 **`dsh-purge-community`**）；挂载 id **32 → 37 个**（`billion-context` 2、`dsh-mnemon` 11、`dsh-unlag` 2、`dsh-purge-community` 5，其余各 1）；`cordis.patch.yml` **29 条顶层 entry／8,032 B／332 行**（＝28 个有效 id〔`univer` 重复覆盖 1 次〕，**无失效行**；失效的 `mcp-dsh-computer-use-win` 已于 2026-12-03 按作者批准删除）。设置快照仍是实体目录 `configs\`（本文件就在其中，可整体转发／搬移；该目录 2026-12-05 由 `插件配置` 更名为 `configs`）。⚠️ **注意 profile 的 `cordis.yml` 现在是空壳**（223 B：只有注释 ＋ `[]`）：生效树由 `package.json` 的 `bundles` ＋ `cordis.patch.yml` 合成，**不要再从 `cordis.yml` 里 grep 挂载 id**，一律用 §4.1 的 `--dump-config` 验证。文里出现的版本号仍只是写作时的参考（见下一条）。
> **怎么用（四步）**：① 看 **§1** 知道装什么 → ② 按 **§2** 备齐前置、按 **§3** 执行命令 → ③ 按 **§4** 逐项验证 → ④ 想把**设置**也复原，照同目录的 [README.md](README.md) 把 `cordis.patch.yml` 与各插件配置文件拷过去，再**重启宿主**。**§5** 是日后维护；**附录**是「装完一般不用看」的细节与参考材料。
> **版本策略（本清单的核心约定）**：**不规定任何插件的版本。** 安装命令只写包名，装的时候取**与当时正在运行的 DSH 版本相匹配的最新版本**。本文里出现的任何版本号都只是**写作时的参考**，不是安装条件；要查当时的最新版本，见 [附录 B.1](#b1-版本策略与怎么查当时的最新版本)。
> **平台**：命令全部是 **Windows + PowerShell** 语法。macOS / Linux 需自行改写，本文不给等价写法。
> **两条最容易踩的坑（先记住）**：① **装得上 ≠ 挂得上**——新版 DSH 有兼容门禁，`add` 成功也可能在启动时被**静默拒挂**，装完**必须**按 §4 验证；② **第 9 条 `dsh-univer-office` 必须先有真 Chrome/Chromium**（§2.5），否则截图与打印 PDF 全部失败。
> ⚠️ 命令里的 `<P>` 是**你自己的 profile 名**（§2.2 教你怎么查），**不要照抄**示例里的名字。

---

## 目录

| 节 | 内容 |
|---|---|
| §1 装什么 | 21 个插件的包名、用途、挂载 id、来源；不要装的东西；安装顺序 |
| §2 前置条件 | 平台与宿主、profile 名与 `dsh` CLI、node 与 pnpm、网络镜像、第 9 条的 Chrome 前置 |
| §3 怎么装 | 备份基线 → 一次装完（含「取最新」与门禁自查）→ 装完必做 |
| §4 怎么验 | `list` ＋ `--dump-config` 逐 id 核对、自检清单、常见失败处置 |
| §5 维护 | 卸载、升级（取最新）、换 DSH 版本后要重做的事、桌面版专属注意 |
| 附录 A / B / C / D | A＝各插件的配置与前置细节；B＝版本策略、门禁原理、市场热挂载、淘汰与选型等参考材料；**C＝设置快照摘要（实体文件在本文件所在目录，把设置也一起搬到新机器）**；**D＝本机现有插件实装台账（2026-12-03 快照；§1.1 的 21 条）** |

---

## 1. 装什么（21 个插件）

**安装顺序**：21 条彼此独立，**顺序无关**；建议照下表 1→21 执行（第 12–19 条是 2026-10-14 起分批补入的：`dsh-mnemon`／`@michengai/dsh-btw`／`dsh-ops`／`dsh-rewind-plugin`、`@changfenhuang/dsh-genui`／`@michengai/dsh-skills-manager`；第 20 条 `dsh-unlag` 2026-11-02 补入；第 16 条 2026-12-03 由 `dsh-deadline-guard` 换成 `dsh-boot-suite`（前者已卸载），第 19 条同日由 `dsh-computer-use-win` 换成 `@copylee/dsh-computer-use`，第 21 条 `dsh-purge-community` 同日补入；细节见 [附录 A](#a-各插件的配置与前置细节)）。第 9 条 `dsh-univer-office` 体积最大（引擎二进制约 226 MB）且额外需要 Chrome 前置，**建议放到最后**。

### 1.1 清单（21 条）

下表「安装标识」就是粘进安装命令的那一串；「挂载 id」是装完验证时要能 grep 到的名字（**它常与包名不同**）。

| # | 安装标识 | 挂载 id | 用途 | 来源 |
|---|---|---|---|---|
| 1 | `dsh-whale-widget` | `dsh-whale-widget` | 输入框上方的余额小鲸鱼挂件（余额、今日用量、峰谷定价、自定义泡泡/音效） | npm；官方仓库 `github.com/MeteorNOX/DeepSeek-Balance-Whale-Widget`（也可直接装 GitHub 源码：`github:MeteorNOX/DeepSeek-Balance-Whale-Widget`，二选一，都取最新） |
| 2 | `dshmarket` | `dsh-market` | 插件市场 GUI（浏览/安装/升级插件） | npm；`github.com/dsh-market/dsh-market` |
| 3 | `dsh-better-sidebar` | `better-sidebar` | 侧边栏增强 | npm；`github.com/omdsh-dev/DSH-better-sidebar` |
| 4 | `dsh-context` | `dsh-context` | 上下文占用面板 ＋ `/context` 命令 | npm；`github.com/bowenliang123/dsh-context` |
| 5 | `dsh-prompt-enhance` | `prompt-enhance` | 提示词增强（把草稿改写成更完整的提示词） | npm；`github.com/rongxingda/dsh-prompt-enhance` |
| 6 | `billion-context` | `bili-native` ＋ `bili-compaction-gate`（**2 条**；后者由包内 `dsh.bundle.patch.yml` 插入、**始终开启不可单独停用**，否则压缩预设永久 pending） | 上下文管理与压缩（注意：它会关闭 DSH 原生自动压缩，见附录 A） | npm；`github.com/ranxianglei/billion-context` |
| 7 | `@michengai/dsh-archive-manager` | `ui-workspace-archive-manager`（只此一条） | 会话归档 | npm；`github.com/MichengAI/dsh-archive-manager` |
| 8 | `dsh-free-search` | `web-search-free` | 免 API key 的搜索 provider（接管宿主 `web` 节） | npm；`github.com/DDDMUC/dsh-free-search` |
| 9 | `dsh-univer-office` | `univer` | Office / Univer 文档读写、截图、打印 PDF（**需 Chrome 前置，见 §2.5**） | npm；`github.com/dream-num/dsh-univer-office` |
| 10 | `dsh-status-rotator` | `status-rotator` | 状态栏文案轮换（**首次装完要重启一次宿主**） | npm；`github.com/01Virex/dsh-status-rotator` |
| 11 | `dsh-cost-meter` | `cost-meter` | 会话成本统计面板与配额条 | npm；`github.com/Han-1413141/dsh-cost-meter` |
| 12 | `dsh-mnemon` | `mnemon-bundle`（内层 `mnemon`） | 分层记忆（运行时记忆／项目档案／记忆空间），可组合来源与策略 | npm；`github.com/omdsh-dev/dsh-mnemon` |
| 13 | `@michengai/dsh-btw` | `michengai-btw` | 一次性只读旁问：`/btw <问题>` 基于当前上下文作答、独立气泡、**不执行工具** | npm；`github.com/MichengAI/dsh-btw` |
| 14 | `dsh-ops` | **`dsh-ops`（只要这 1 条）**。0.5.4 起不再按 mode 拆 id：`global`／`presets.minimal|standard|ptc|ops-ptc|cordis`／`discovery`／`resultCache`／`panel`／`tui`／`disk` 全是这条 entry 的 `config` 开关（旧的 `mode-*`／`discovery`／`panel`／`tui`／`shell`／`file`／`ptc`／`hide-official`／`background` 模块仍导出，但**不再插 id**——profile 里残留旧行只会打 `not found`） | Windows 下的 bash／PowerShell 7 与 Rust 高速读写检索工具面（**Windows x64**） | npm；`github.com/T-Auto/dsh-ops` |
| 15 | `dsh-rewind-plugin` | `dsh-rewind-plugin` | 同窗口内对话回退（↶ 按钮／`/rewind`／`/undo`），可一并还原工作区文件 | npm；`github.com/SiriLee/dsh-rewind` |
| 16 | `dsh-boot-suite` | `dsh-boot-suite` | 开机动画与启动模板：两幕动画（默认档案暖白 ＋ 鲸鱼娘扫描睁眼，2K／4K 可切）、导入视频/图片、三段转场、11→6 套配音音色与 5 种音效、聊天背景／循环视频、内置 iframe 启动模板（全景大肥鱼-含彩蛋版）；**更新前自动回滚**。只在桌面 App 窗口显示 | npm；`github.com/LeeRolling/dsh-boot-suite` |
| 17 | `@changfenhuang/dsh-genui` | `genui` | 生成式 UI（GenUI）：回复里可用 dsh-ui 围栏渲染表格／图表／表单／mermaid／3D 等可交互组件（表格长文本重叠自 0.16 起可用 `table.wrap` 按列折行，默认关；详见 [附录 A](#a-各插件的配置与前置细节)） | npm；`github.com/omdsh-dev/dsh-genui` |
| 18 | `@michengai/dsh-skills-manager` | `skills-manager` | 技能管理面板：按来源浏览／启停／查看正文／新建与导入（ZIP、技能文件夹、SKILL.md）／GitHub 技能仓库 | npm；`github.com/MichengAI/dsh-skills-manager` |
| 19 | `@copylee/dsh-computer-use` | `copylee-computer-use` | Windows 电脑操作（computer use）：看屏幕、点鼠标、敲键盘，工具面 `computer`／`computer_batch`／`windows`／`ui_elements`／`show_user`／`clipboard` 等；操控时屏幕泛橙色光晕，可圈画示范、划禁区、把需要你本人做的步骤圈出来让你点选（**Windows x64，且要跑在桌面版／Electron 宿主里**） | npm；`github.com/copylee711/dsh-computer-use` |
| 20 | `dsh-unlag` | `dsh-unlag` ＋ `hmr`（**2 条**；包内 patch 把宿主 `hmr` entry 的 `disabled: false` 打开） | 桌面端刷新按钮：改插件不重启就能生效、开久了卡了手动点一下，可选「按下刷新时重建界面」，Agent 也能自助刷新（默认关）；**只出现在桌面 App 窗口**，浏览器版没有 | npm；`github.com/regrevia/dsh-unlag`（也可直接装 GitHub 源码：`github:regrevia/dsh-unlag`，二选一，都取最新） |
| 21 | `dsh-purge-community` | `dsh-purge` ＋ `dsh-purge-redteam` ＋ `dsh-purge-presets` ＋ `dsh-purge-redteam-store` ＋ `dsh-purge-redteam-ui`（**5 条**；另把旧红队包的 5 条 id 置 `disabled`） | 提示词／规则的清洗与管理：状态自检、本机备份与回滚、演练台（redteam）与自带 `unrestricted` agent 预设；会**尝试**改宿主文件（`resources\app.asar.purge-handoff.json` 是它的补丁交接标记；本机 `phase: "failed"`，只把 `runtime\cli\bin\dsh.cmd` 改成了包装脚本），**宿主升级后要重跑一次它的安装** | **GitHub Release tarball**（npm 上 `dsh-purge` 只是 0.0.0-stage 占位，`dsh-purge-community` 不在 npm）：`github.com/kingcharleslzy-ai/dsh-purge` |

> **说明（口径已定）**：本表＝**本机现在真实装着的插件**——作者口径：「把 02 目录从「📦 已归档」改成「维护中」；插件清单按现有清单算，以现在的状态来」，以及「**我只要我安装的插件，让新的 DSH 或新电脑的 DSH 读完这个文件就能自行安装**」。原第 6／8／13 条（`@liustack/modlens`、`@linxin666/dsh-client-ui-skill-explorer`、`@michengai/dsh-agency-agents`）只装在旧的普通 profile（`0.2.0-rc.2`），**那套 profile 已于 2026-10-29 删除，所以现在本机哪都没有这三条**（内容不丢：仍在附录 A 尾部与附录 D 作历史备查）。**照本表装完 ⇒ 与你现在这台桌面版一致**。**2026-10-28** 补入第 19 条 `dsh-computer-use-win`；**2026-11-02** 补入第 20 条 `dsh-unlag`（19 → 20 条）；**2026-11-16** 第 16 条由 `dsh-task-progress` 换成 `dsh-deadline-guard`；**2026-12-03** 第 16 条换成 `dsh-boot-suite`、第 19 条换成 `@copylee/dsh-computer-use`、补入第 21 条 `dsh-purge-community`（20 → **21 条**）。
> **复核（2026-12-03）**：本表 21 条与本机桌面版 `package.json` 的 **21 个依赖完全一致**（实装版本见附录 D），`dsh plugin --profile desktop list` 报 **`21 packages`、全程无 `incompatible with`**；挂载 id **37 个**（第 6 条 `billion-context` 占 2 个：`bili-native`＋`bili-compaction-gate`；第 12 条 `dsh-mnemon` 占 **11 个**；第 20 条 `dsh-unlag` 占 2 个：`dsh-unlag`＋宿主 `hmr`；第 21 条 `dsh-purge-community` 占 **5 个**；其余 17 条各占 1 个）。**35 启用／2 停用**（停用的是 `mnemon-strategy-general` 与 `mnemon-strategy-scoped`，包默认关；`auto-capture`／`light-context` 被本机 patch 显式打开）。

### 1.2 不要装的三类（避免装重复或装错）

- **DSH 自带的 bundle 不要用 `dsh plugin add` 装**：本机 `0.2.2-rc.5` 自带 **7 个**——`@deepseek-ai/dsh-base`、`@deepseek-ai/dsh-web-app`、`@deepseek-ai/dsh-experimental-voice-input-bundle`、`@deepseek-ai/dsh-experimental-session-titles-bundle`、`@deepseek-ai/dsh-experimental-terminal-bundle`、`@deepseek-ai/dsh-experimental-cot-translation-bundle`、`@deepseek-ai/dsh-experimental-session-search`（`agent-team-profile` 已不在 bundles 里）。它们由 DSH 安装树自己提供，装重复会破坏 profile。
- **试装后已淘汰的 4 个不要装**：`dsh-ppt`、`dsh-office-tools`、`@zhtx2026/dsh-pdf`、`@vectorize-io/hindsight-coding-agents`。结论：在「编辑既有 Office 文件」这件事上，它们都不能替代第 9 条 `dsh-univer-office`（选型经过见 [附录 B.4](#b4-已淘汰与已选定的插件参考)）。
- **别按 `bundles` 条数硬核对**：`dsh.profile.bundles` 的条数随宿主版本浮动（DSH 启动时会并入自带的），**只认「21 个插件都在、37 个挂载 id 都 grep 得到」**（§4.1；其中 `mnemon-strategy-general`／`mnemon-strategy-scoped` **默认停用**属正常；mnemon 的 10 个从属 id 挂在 `mnemon-bundle` 下面、缩进两级）。完整顺序可直接读 profile 的 `package.json` 或 `dsh plugin --profile <P> list`。

---

## 2. 前置条件（缺一不可）

### 2.1 平台与宿主

- **操作系统**：Windows（本机实测 Windows 11）。命令为 PowerShell 7 语法，PowerShell 5.1 下多数命令同样可跑。
- **DSH 已安装并能启动**，且你知道自己用的是哪一种宿主：
  - **普通 profile**：自己用命令行起的 `dsh web --profile <P> …`；
  - **桌面版**：`DeepSeek Harness.exe`（Electron 应用，启动时自带 `DSH_PROFILE=desktop`）。
- **桌面版 vs 普通 profile 的差异**（装之前先确认你是哪种）：

| 事项 | 普通 profile | 桌面版 |
|---|---|---|
| `dsh` CLI 用哪个 | PATH 里的 `dsh`，或版本目录里的 `dsh.cmd` | **桌面版自带**：`<桌面版安装目录>\resources\runtime\cli\bin\dsh.cmd`（**待补充：具体路径随安装位置不同**；用 2.2 的搜索命令定位） |
| `--profile` 写在哪儿 | 子命令**之后**（`dsh plugin --profile <P> add …`） | 同样要在子命令之后；写到前面会报 `profile "desktop" is managed exclusively by the Electron application` |
| `--dump-config` | 直接可用 | **被独占拒绝**（同上错误）→ 用 §4.1 的「孪生 profile」办法 |
| 手改 `cordis.patch.yml` 后 | 重启 `dsh web`（浏览器 F5 不重读配置） | 必须**重启整个桌面版** |
| 装插件时 | 无特殊 | 宿主在跑时偶发 `[EPERM] … rename '…\pnpm-lock.yaml.<数字>' -> '…\pnpm-lock.yaml'` → **原样重跑那一条即可** |

### 2.2 找到你的 profile 名与 `dsh` CLI

profile 名**通常就是你的 DSH 版本号**，也可能自建过别的名字（如 `web`）。**本机现在只有 `desktop`**（宿主 `0.2.2-rc.5`；旧的 `0.2.0-rc.2` 已于 2026-10-29 删除）。**先查**：

```powershell
$env:DSH_HOME                                                   # 默认 C:\Users\<你>\.dsh
Get-ChildItem "$env:DSH_HOME\profiles" -Directory | Select-Object Name   # 现有 profile 列表
dsh --version                                                   # 当前 dsh CLI 版本
(Get-Command dsh).Source                                        # 这个 dsh 到底来自哪个目录
# 桌面版找不到 CLI 时（<桌面版安装目录> 换成你的安装位置）：
Get-ChildItem '<桌面版安装目录>' -Recurse -Filter dsh.cmd | Select-Object -First 3 FullName
```

- `dsh plugin` **必须**带 `--profile`，缺了会直接报 `error: required option '--profile <name>' not specified`。
- **还没有 profile**：用 `dsh web --from-default-profile web` 从 DSH 自带模板初始化一个再启动（名字可自定）。
- `dsh plugin --profile <P> <pnpm 参数…>` 本质是**把这些参数转发给 pnpm**（`add` / `remove` / `list` 等）。它要往 profile 目录写文件，**受权限限制**：受限沙箱里会报 `EPERM: operation not permitted, open '…\package.json.lock'`，请用有写权限的账户执行。
- ⚠️ **判断兼容性时必须用「与宿主同版本」的 CLI**。机器上若残留旧版本目录（例如 `…\.dsh-win\versions\<旧版本>\dsh.cmd`），拿它操作新 profile 会报**假告警**。稳妥做法：一律用**绝对路径**指向宿主同版本的 CLI，例如 `& "$env:USERPROFILE\.dsh-win\versions\<你的版本>\dsh.cmd" plugin --profile <P> list`；桌面版用 2.1 表里那个自带 `dsh.cmd`。

### 2.3 node 与 pnpm

- **宿主自己能跑起来，说明它所依赖的 node 已经就位**：桌面版自带 node 与 pnpm；普通 profile 用系统 node 与 pnpm。
- **版本要求**：以**你当时宿主的实际要求为准**——插件的 `engines.node` / `engines.pnpm` 声明只是各自包的自我要求，安装时若被拒，按报错处理即可。**待补充**：本文不给出必须满足的 node / pnpm 具体版本号（本机写作时观察到的是 node 24.x、pnpm 11.x/12.x，仅供参考）。
- 自查：`node -v`、`pnpm -v`（若 `pnpm.ps1` 被 ExecutionPolicy 拦住，用 `pnpm.cmd -v`）、`(Get-Command pnpm).Source`。**桌面版不用管外部 pnpm**。
- 某些插件在安装时会触发 pnpm 的构建/发布龄策略（见 §3.2 末尾），报错信息里会给出需要放行的确切字符串，照做即可。

### 2.4 网络与镜像

- **npm 源**：默认走官方 registry；国内可换镜像（**可选**）：
  ```powershell
  dsh plugin --profile <P> add <包名> --registry=https://registry.npmmirror.com/
  # 或写进 <P>\pnpm-workspace.yaml 永久生效：registry: https://registry.npmmirror.com/
  ```
- **GitHub 可达**：第 1 条若选 GitHub 源码方式，pnpm 会去 `codeload.github.com` 拉 tarball（**不走 registry**），必须能连 github.com（直连或代理）；不通时典型报错 `Failed to connect to github.com port 443 after … ms`。
- 第 9 条还要单独为**浏览器下载**设镜像（§2.5），那条走的是 `PUPPETEER_DOWNLOAD_BASE_URL`，与 registry 无关。

### 2.5 第 9 条专属前置：一个真 Chrome/Chromium（漏做则截图/打印 PDF 必失败）

**症状**：`univer_screenshot` / `univer_print_pdf` 报 `Error [UNIVER_RENDER_RENDER_FAILED]: Failed to launch the browser process:  Code: 0`（后面通常还跟着空 `stderr:` 与 pptr.dev 排错链接）。

**原因**：该插件渲染时只在自己固定的缓存目录里找 Chrome/Chromium（默认 `%USERPROFILE%\.cache\univer-cli-sdk\browsers`，可用环境变量 `UNIVER_RENDER_BROWSER_CACHE` 改）。目录为空时它会回退用 Edge，而 Edge 在这种无头上下文里会以 exit code 0 提前退出、真浏览器变孤儿 ⇒ 看起来就是「进程正常退出但没有 DevTools 地址行」。**不是权限或缺少浏览器的问题。**

**做法（二选一，推荐 A）**：

```powershell
# A. 让插件下载它期望的 Chrome 到自己的缓存目录（走国内镜像）
$env:PUPPETEER_DOWNLOAD_BASE_URL='https://cdn.npmmirror.com/binaries/chrome-for-testing'
npx @puppeteer/browsers install chrome@<插件期望的 buildId> --path "$env:USERPROFILE\.cache\univer-cli-sdk\browsers"

# B. 你机器上已有 Chrome/Chromium —— 直接指给它，绕开目录查找（无需下载）
$env:UNIVER_RENDER_BROWSER = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
#   或写进插件配置项 browserExecutablePath（设置 → 插件 → dsh-univer-office）
```

- **待补充**：方案 A 里的 `<插件期望的 buildId>` **无法在本文中预先确定**（它由你装的那个插件版本决定）。写本文时（2026-10-12）本机观察到的是 `150.0.7871.24`，**仅供参考**；实际安装时以**报错信息里给出的 buildId** 为准，或直接用方案 B。
- 装完应有 `%USERPROFILE%\.cache\univer-cli-sdk\browsers\chrome\win64-<buildId>\chrome-win64\chrome.exe`。**不用改 DSH 配置、不用重启**，插件下次渲染即会找到它。
- **验证**（随便一个 `.univer` 文件的 Sheet 或 Doc；手头没有就先建一个空白 `.univer` 文件）：`univer_screenshot` 应返回 `ok: true` 并产出 PNG；`univer_print_pdf` 应返回 `ok: true` 与 `pageCount`。
- ⚠️ `univer_screenshot` 的 `range` 只写纯 A1 区间，工作表名用另一个参数：`sheetName:"Sheet1", range:"A1:B5"`；写成 `range:"Sheet1!A1:B5"` 会报 `SCREENSHOT_INVALID_INPUT`。
- 若仍失败：清掉失败渲染留下的无头孤儿进程（只匹配 puppeteer 的临时 profile，不影响日常浏览器）：
  ```powershell
  Get-CimInstance Win32_Process -Filter "Name='msedge.exe'" |
    Where-Object { $_.CommandLine -match 'puppeteer_dev_chrome_profile' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
  ```

---

## 3. 怎么装

### 3.1 先备份 + 记录基线

```powershell
$P    = '<P>'                                                    # ← 你的 profile 名（§2.2）
$prof = Join-Path "$env:DSH_HOME\profiles" $P
Copy-Item $prof "$env:DSH_HOME\profiles\.backup-$P-$(Get-Date -Format yyyyMMdd-HHmmss)" -Recurse
dsh plugin --profile $P list                                     # 装前清单
dsh --profile $P --dump-config > dump-config-before.yml          # 装前整树（桌面版会被拒，改用 §4.1 孪生 profile）
```

> 整目录备份很大（含 `node_modules`）。只要回退能力的话，至少备份这 4 个文件：`package.json`、`pnpm-lock.yaml`、`pnpm-workspace.yaml`、`cordis.patch.yml`。
> 本工作区的习惯是**改动前留回退点**：备份放固定备份目录（不要放临时目录），并在变更记录里登记路径。

### 3.2 一次装完（只写包名，不写版本）

```powershell
$P = '<P>'                                          # ← 你的 profile 名
$R = '--registry=https://registry.npmmirror.com/'   # 可选：国内镜像；不需要就从下面的命令里删掉 $R

$pkgs = @(
  'dsh-whale-widget'                                  #  1（或改用：'github:MeteorNOX/DeepSeek-Balance-Whale-Widget'）
  'dshmarket'                                         #  2
  'dsh-better-sidebar'                                #  3
  'dsh-context'                                       #  4
  'dsh-prompt-enhance'                                #  5
  'billion-context'                                   #  6
  '@michengai/dsh-archive-manager'                    #  7
  'dsh-free-search'                                   #  8
  'dsh-univer-office'                                 #  9（装完必须做 §2.5 的 Chrome 前置）
  'dsh-status-rotator'                                # 10（首次装完要重启一次宿主）
  'dsh-cost-meter'                                    # 11
  'dsh-mnemon'                                        # 12
  '@michengai/dsh-btw'                                # 13
  'dsh-ops'                                           # 14（0.5.4：只挂 1 个 id `dsh-ops`，mode／discovery 全是它的内部开关）
  'dsh-rewind-plugin'                                 # 15
  'dsh-boot-suite'                                    # 16（开机动画／启动模板；只在桌面 App 窗口显示）
  '@changfenhuang/dsh-genui'                          # 17（生成式 UI）
  '@michengai/dsh-skills-manager'                     # 18（技能管理面板）
  '@copylee/dsh-computer-use'                         # 19（Windows 电脑操作；工具面 computer／computer_batch／windows／ui_elements 等）
  'dsh-unlag'                                         # 20（桌面端刷新按钮；只在桌面 App 窗口显示）
  'dsh-purge-community'                               # 21（提示词／规则清洗与回滚；npm 上无此包，装法见下方注意）
)

foreach ($p in $pkgs) { dsh plugin --profile $P add $p $R }
```

- **「取最新版本」的口径**：命令里**不写 `@版本`**，pnpm 会解析当时的最新发布版；想强制要最新标签可用 `<包名>@latest`。若某个包解析到的版本明显落后，多半是被 pnpm 的**最小发布龄策略**挡住了——按报错提示把该版本加进 `<P>\pnpm-workspace.yaml` 的 `minimumReleaseAgeExclude` 白名单，或直接用 `@latest` 再试。
- 带 `@scope/...` 的参数**建议加引号**（PowerShell 里 `@` 开头有特殊含义）。
- 每条成功的输出形如 `Packages: +N` / `dependencies: + <包名> <版本>` / `Done in … using pnpm …`；出现 `[WARN] Issues with peer dependencies found` 属正常。
- **`add` 一条会顺带重算整棵依赖**，可能把别的插件升到更新版本（也可能显示 `Packages: +1 -N`）。所以：**要么全量按本节一次装完，要么升级前先做 §3.1 的备份。**
- **git 源码包需要构建脚本时**会硬失败：`ERR_PNPM_GIT_DEP_PREPARE_NOT_ALLOWED`；按报错里给出的**精确 resolution** 写进 `<P>\pnpm-workspace.yaml` 的 `allowBuilds`（不能用裸包名或 `*`，实测无效）。
- 第 9 条会拉进约 226 MB，明显更慢；第 10 条首次装完要重启一次宿主；第 14 条 `dsh-ops` 目前只发布 **Windows x64** 版本（本机桌面版已装）；第 21 条 `dsh-purge-community` **不在 npm**（`dsh-purge` 这个 npm 名只是 0.0.0-stage 占位）：包内 `dsh.install` 声明了首选 tarball，装法＝`dsh plugin --profile $P add https://github.com/kingcharleslzy-ai/dsh-purge/releases/download/v<版本>/dsh-purge-community-<版本>.tgz`（或 `github:kingcharleslzy-ai/dsh-purge`），同样要能连 github.com；装完本机 `package.json` 里会记成 `file:…\dsh-purge-community-<版本>.tgz`。

### 3.3 装完必做

1. **重启一次宿主**（普通 profile 重启 `dsh web`；桌面版重启整个应用），然后刷新界面。
   - 从**插件市场**（`dshmarket`）装的插件是**热挂载**，会带着 `mkt-` 前缀的临时 id，带设置页的插件会报「…设置区尚未注册」——**重启即好**（原理见 [附录 B.3](#b3-市场热挂载原理参考)）。
   - 装完 `dsh-status-rotator` 的**第一次**也必须重启。
2. **完成 §2.5 的 Chrome 前置**（如果装了第 9 条），并各跑一次截图与打印 PDF。
3. 想改插件设置就进「设置 → 插件配置」；注意：**插件设置页保存的值会写进 profile 的 `cordis.patch.yml`**（不存在单独的 settings 文件）。所以改完设置要**重启宿主**，且**设置页开着时不要直接点保存**（内存里可能是旧值）。手改 `cordis.patch.yml` 也一样：普通 profile 重启 `dsh web`，桌面版重启整个应用。想把**设置**也一起搬到新机器 → 见 **附录 C：插件设置快照**。

---

## 4. 怎么验（**必做**）

新版 DSH 的兼容门禁会**静默拒绝挂载**声明不满足宿主的插件——`add` 成功不等于会用上。验收只看**挂载 id**。

### 4.1 三条命令

```powershell
dsh plugin --profile $P list                      # ① 看包在不在、有没有 incompatible 告警
dsh --profile $P --dump-config > dump-config-after.yml   # ② 导出整树，核对挂载 id

# ③ 逐个 id 精确匹配（期望：每行右边都是 1 —— 37 个 id 各 1 行；general／scoped 包默认停用但仍在树里）
$ids = 'dsh-whale-widget','dsh-market','better-sidebar','dsh-context','prompt-enhance',
       'bili-native','bili-compaction-gate','ui-workspace-archive-manager','web-search-free',
       'univer','status-rotator','cost-meter','genui','skills-manager','michengai-btw',
       'dsh-ops','dsh-rewind-plugin','dsh-boot-suite','copylee-computer-use','dsh-unlag','hmr',
       'dsh-purge','dsh-purge-redteam','dsh-purge-presets','dsh-purge-redteam-store','dsh-purge-redteam-ui',
       'mnemon-bundle','mnemon','mnemon-source-runtime','mnemon-source-documents',
       'mnemon-source-memory-spaces','mnemon-source-skills','mnemon-strategy-default-three-tier',
       'mnemon-strategy-general','mnemon-strategy-auto-capture','mnemon-strategy-light-context',
       'mnemon-strategy-scoped'
$ids | ForEach-Object { '{0,-30} {1}' -f $_, (Select-String -Path dump-config-after.yml -Pattern "^\s*- id: $_\s*$").Count }
```

- 期望：`list` 末尾出现 **`21 packages`**，且**全程没有** `incompatible with` / `startup denies`；上面 37 个 id **各恰好 1 行**（mnemon 的 10 个从属 id 缩进在 `mnemon-bundle` 下；`hmr` 是宿主 entry，由第 20 条打开）。
- **不要用宽匹配数验收**（例如 `id: univer` 会把 `/univer-viewer/...` 也数进去）。整份 dump 的行数会随宿主浮动，**只认 id**。
- **桌面版**：`--dump-config` 会被独占拒绝，用「孪生 profile ＋ junction」绕开——复制一份配置、把 `node_modules` 用 junction 指过去，再用另一个名字 dump：

  ```powershell
  $src = "$env:DSH_HOME\profiles\desktop"
  $v   = "$env:DSH_HOME\profiles\desktop-verify"
  $DshCli = '<桌面版安装目录>\resources\runtime\cli\bin\dsh.cmd'      # 待补充：按你的安装位置定位（§2.2）
  New-Item -ItemType Directory -Path $v -Force | Out-Null
  foreach ($n in 'package.json','pnpm-workspace.yaml','pnpm-lock.yaml','cordis.patch.yml','cordis.yml') {
    Copy-Item (Join-Path $src $n) (Join-Path $v $n) -Force
  }
  New-Item -ItemType Junction -Path (Join-Path $v 'node_modules') -Target (Join-Path $src 'node_modules') | Out-Null
  & $DshCli --profile desktop-verify --dump-config > dump-desktop.yml
  # 核对完必须拆除，且只能删 junction（不要用 Remove-Item -Recurse 对着它跑）：
  cmd /c rmdir "$v\node_modules"        # 然后整个 desktop-verify 目录删掉
  ```

- **只 grep 到一部分 id 怎么办**：先在 `dsh plugin … list` 的输出里搜 `incompatible with`（门禁拦下，原理见 [附录 B.2](#b2-兼容门禁的工作原理参考)）。多数情况**换到更旧的版本就能过**；确要强上见 §5.4。

### 4.2 自检清单（逐项打勾）

- [ ] `dsh plugin --profile <P> list` 列出 **21 个包**（末尾 `21 packages`，无 `incompatible with`）
- [ ] `<P>\node_modules\` 下这 21 个包都在：`dsh-whale-widget`、`dshmarket`、`dsh-better-sidebar`、`dsh-context`、`dsh-prompt-enhance`、`billion-context`、`@michengai/dsh-archive-manager`、`dsh-free-search`、`dsh-univer-office`、`dsh-status-rotator`、`dsh-cost-meter`、`dsh-mnemon`、`@michengai/dsh-btw`、`dsh-ops`、`dsh-rewind-plugin`、`dsh-boot-suite`、`@changfenhuang/dsh-genui`、`@michengai/dsh-skills-manager`、`@copylee/dsh-computer-use`、`dsh-unlag`、`dsh-purge-community`
- [ ] `--dump-config` 里 37 个挂载 id 各精确匹配 1 行（`mnemon-strategy-general`／`-scoped` 包默认停用，也在树里）
- [ ] `package.json` 的 `dsh.profile.bundles` ＝ 自带 bundle ＋ 21 个插件（**本机 2026-12-03 实测 28 条** ＝ **7 个**官方自带 ＋ 21 个插件；7 个官方自带＝`@deepseek-ai/dsh-base`／`@deepseek-ai/dsh-web-app`／`@deepseek-ai/dsh-experimental-voice-input-bundle`／`@deepseek-ai/dsh-experimental-session-titles-bundle`／`@deepseek-ai/dsh-experimental-terminal-bundle`／`@deepseek-ai/dsh-experimental-cot-translation-bundle`／`@deepseek-ai/dsh-experimental-session-search`；其余 21 条恰好一一对应 §1.1 的 21 个包；**别看条数，看内容**）
- [ ] **已重启过一次宿主**（普通 profile 重启 `dsh web`；桌面版重启整个应用），随后刷新界面
- [ ] 第 9 条已按 §2.5 备好 Chrome，且 `univer_screenshot` 与 `univer_print_pdf` **各成功跑过一次**（都 `ok: true`）
- [ ] 新开一个会话，能看到新插件的工具（例如 `dsh-ops` 的 `ops_*` 工具面、`genui` 的 dsh-ui 渲染）；旧会话里看不到属正常（热挂载）
- [ ] 设置页能看到对应条目：`prompt-enhance` 节、「状态文案」、免费搜索 provider 节、cost-meter 面板
- [ ] 已知的取舍：第 6 条 `billion-context` 会**关闭 DSH 原生自动压缩**（手动 `/compact` 仍在）；要保留原生压缩就别装它，或按 [附录 A](#a-各插件的配置与前置细节) 用环境变量关掉它的接管
- [ ] 不想让第 9 条的实时预览浮窗/审阅卡片拖慢大文件：设置 → 插件 → `dsh-univer-office`，把 "Open live previews automatically" 与 "Show review cards in the conversation" 都关掉（详见附录 A）
- [ ] **桌面版另有**：`--profile` 写在子命令之后；dump 走 §4.1 的孪生 profile；手改 `cordis.patch.yml` 后重启过整个应用

### 4.3 常见失败与处置

- **启动时 `patch: entry "…" not found` 告警是已知无害的**（本机 2026-11-16 清理后已无这类行，见附录 C.1／D；内容随宿主版本不同，可能不出现）：
  ```
  dsh: [<某插件>] patch: entry "<某 entry id>" not found
  dsh: [...\cordis.patch.yml] patch: entry "<某 entry id>" not found
  ```
  含义是「插件包内的补丁想改某个官方组件，而这个宿主没有那个组件」——补丁被忽略，**不影响插件本身挂载**。判定插件挂没挂上**永远以 `--dump-config` 的 `- id:` 为准**。
- **设置区报「…设置区尚未注册」** ⇒ 是市场热挂载的临时 id 导致的，**重启宿主**即可（附录 B.3）。
- **`univer_screenshot` / `univer_print_pdf` 报 `Code: 0`** ⇒ §2.5，缺 Chrome。
- **`add` 报 `EPERM … rename pnpm-lock.yaml.<数字>`** ⇒ 宿主占用锁文件，**原样重跑**。
- **`ERR_PNPM_GIT_DEP_PREPARE_NOT_ALLOWED`** ⇒ 按报错里的精确 resolution 写 `allowBuilds`（§3.2）。
- **装了却用不上（工具/面板不出现）** ⇒ 先重启宿主，再查 §4.1 的 id；仍不行就看 §5.4。

---

## 5. 维护

### 5.1 卸载

```powershell
$P = '<P>'
dsh plugin --profile $P remove <包名>        # 别名：uninstall / rm
```

- 卸载只动 `package.json` / `pnpm-lock.yaml` / `node_modules`，**不会**清插件自己的数据目录（例如 `%DSH_HOME%\storages\<插件>\`、`%DSH_HOME%\status-rotator\config.json`），也不会清空壳 scope 目录与插件注册的技能副本——不再用就手工删（删前 `(Get-Item).FullName` 对一下路径）。
- **卸载后要重启宿主**（同安装），否则正在跑的进程仍持有它的工具与注入。

### 5.2 升级（同样不写版本）

```powershell
dsh plugin --profile $P add <包名>@latest      # 或直接 add <包名>，pnpm 解析最新
```

- 升级前先备份（§3.1）；升级后一般刷新界面即可，**改了插件宿主端代码的要重启宿主**。走市场 GUI 升级也行，市场装完记得重启。
- 想回退：`add <包名>@<较旧版本>`，或从 §3.1 的备份恢复。

### 5.3 换了 DSH 版本之后要重做的事

1. **重跑 §4.1 的验证**（门禁判定会变：新宿主可能接受或拒绝不同的插件版本）。
2. 逐个确认插件的**设置页**还在（`prompt-enhance`、「状态文案」、免费搜索、cost-meter、`dsh-univer-office`）。
3. 重新确认第 9 条的 Chrome 仍可用（§2.5 的验证），必要时重设 `UNIVER_RENDER_BROWSER`。
4. 重新确认第 10 条的状态文案面板与第 2 条的市场入口可用（这两条最依赖宿主客户端 API）。
5. **待补充**：各插件对**新宿主版本**的 peer 兼容情况无法预先给出——一律以 §4.1 的实测为准。

### 5.4 硬要用被门禁拦下的插件（风险自负）

```powershell
dsh plugin --profile <P> allow-version <包名>@<版本> --dsh-version <当前宿主版本> --accept-risk
dsh plugin --profile <P> version-exemptions                 # 查看已有豁免
dsh plugin --profile <P> revoke-version <包名>@<版本> --dsh-version <当前宿主版本>   # 撤销
```

豁免是**逐精确版本**的（包版本 × 宿主版本）。客户端 API 是否真的兼容未知，**出现白屏等异常就撤销**。

---

## 附录 A：各插件的配置与前置细节

> 装完一般不用动这些；只有想改行为、或某功能报错时才来查。**这里不含版本要求**。

| 插件 | 配置位置 / 注意 |
|---|---|
| `dsh-whale-widget` | 读 `DEEPSEEK_API_KEY`（`%DSH_HOME%\.credentials.yaml`）；状态文件 `%DSH_HOME%\.dshw-*.json` 与 `whale-audio` / `whale-roles` / `whale-bubble-imgs` 目录 |
| `dshmarket` | GUI 左侧「插件」页的市场入口；安装源选择存在设置 `dsh.plugin-manager.install-registry`（可选「中国大陆镜像源」）；它装插件走热挂载（附录 B.3） |
| `dsh-better-sidebar` | profile 里可设 `agentOpenTools`（本机 `false`）与 `guideOrder`（8 项，本机＝`files`／`terminal::new`／`git`／`dsh-context`／`browser::new`／`subagent`／`sidechat`／`dsh-mnemon:memory`）；客户端入口由包内 `cordis.patch.yml` 注入 |
| `dsh-context` | 面板 ＋ `/context` 命令；无需配置。挂载 id ＝ **`dsh-context`**（包内 `cordis.patch.yml` 声明的就是它；2026-10-28 复核确认，profile 的 `cordis.patch.yml` 里也有同名覆盖条目） |
| `dsh-prompt-enhance` | 无独立配置文件，设置页的 `prompt-enhance` 节（值落在 profile 的 `cordis.patch.yml`）；增强用**当前会话模型**，回退宿主的默认模型 ⇒ 需要可用的模型凭据。**单次增强输出上限 `maxOutputTokens` 默认 2048、范围 256–32768**：报「重写结果达到输出上限（maxOutputTokens）」就调大（常用 8192），改完**重启宿主**；若仍报同一错＝模型自身输出上限也在卡，改用 `provider` / `model` 成对覆盖；报超时就把 `timeoutMs`（默认 60000，上限 600000）调大 |
| `billion-context` | 配置 `~\.config\billion-context\billion-context.json`；日志/状态 `~\.local\state\billion-context\bili.log`；加载即起一个本地代理（管理台 `http://127.0.0.1:<port>/__bili/`，健康检查 `/__bili/health`）；**会关掉 DSH 原生自动压缩**（`compaction-basic` 变 `disabled: true`）；要保留原生压缩就设环境变量 `BILI_NATIVE_DSH=0` 或不装它 |
| `@michengai/dsh-archive-manager` | 默认 `writeEveryEvents: 200` / `writeIntervalMs: 5000`；数据在 `%DSH_HOME%\storages\session_projcache_archive_manager_v2\` |
| `dsh-free-search` | 接管宿主 `web` 节（`searchProvider: ddg` ＋ **`fetchProvider: fs-quality-fetch`**，`ddg` 只是该插件 provider 的固定 id）；默认引擎 `bing`（`bingMarket: zh-CN`）；设置页可切引擎/填 key/测引擎，`/free-search-engine` 弹窗切换；`safeSearch: off｜moderate｜strict`；国内让 DDG 走代理要给 dsh 进程设 `NODE_USE_ENV_PROXY=1` ＋ `HTTPS_PROXY`；它的 `web_fetch` **无 SSRF 防护** |
| `dsh-univer-office` | **渲染前置见 §2.5**。可选配置：`browserExecutablePath`、`resourceCacheRoot`、三个超时（默认 120000）、`tools` / `skills`（默认 true）、`telemetry`（默认 true）；环境变量 `UNIVER_RENDER_BROWSER` / `UNIVER_RENDER_BROWSER_CACHE` / `PUPPETEER_DOWNLOAD_BASE_URL`。**两个客户端预览开关**（改完实时生效）：`autoOpenLivePreview`（默认 true，自动开实时预览浮窗）、`conversationReviewCards`（默认 true，每回合尾部审阅卡）——大文件会明显卡顿，建议都关（设置 → 插件 → `dsh-univer-office`；关掉后仍可在文件树里按需点开预览） |
| `dsh-status-rotator` | **首次安装要重启一次宿主**（之后热生效）。配置 `%DSH_HOME%\status-rotator\config.json`；设置入口「设置 → 状态文案」（词库包启停、自定义文案、轮换间隔、打字机速度、`labelSource`、随机权重、日夜渐变、鲸尾、弹幕与标题模板、`{elapsed}` / `{phase}` 等占位符） |
| `dsh-cost-meter` | 面板 ＋ 输入框上方配额条；账本 `%DSH_HOME%\storages\cost-meter\ledger.json`；余额/配额功能需要对应 provider 的凭据；峰时为 UTC 01:00–04:00 与 06:00–10:00，周末与中国法定节假日全天为谷时；价格可一键从官方文档同步 |
| `dsh-mnemon` | 配置写在 profile 的 `cordis.patch.yml` 的 `mnemon` 条目（见 C.1）；设置页另有「记忆」卡片。数据默认落在**当前工作区**的 `.mnemon\data\<空间>\mnemon.db`（`storageScope: workspace`；用户画像同理，除非把 `runtimeUserScope` 改成 `global`）；嵌入服务默认按 Ollama 协议找 `http://localhost:11434`——本机未装 Ollama ⇒ **目前只有关键词＋图谱召回、没有向量召回**，卡片显示「嵌入服务不可达」属正常读数。记忆数据**不随卸载自动删除** |
| `@michengai/dsh-btw` | 无独立配置文件。斜杠命令 `/btw <问题>`：**只回答、不执行工具**（不读新文件、不联网、不改代码），答案渲染在独立气泡里 |
| `dsh-ops` | **0.5.4 起只插 1 个挂载 id：`dsh-ops`**，全部行为改成这一条 entry 的 `config` 开关：`global{bash,hidePwsh,hideOfficialTools,dynamicTools,forceDefaultOpsPtc}`、`presets.{minimal,standard,ptc,ops-ptc,cordis}`（五个预设都 `enabled: true`，可逐个关；`ops-ptc` 另开 `batchingGuidance`，首轮注入批量教学）、`discovery`、`resultCache`、`panel`（本机 `false`）、`tui`（本机 `false`）、`download-guard`（本机 `false`）、`disk`。旧的 `dsh-ops-shell`／`-file`／`-ptc`／`-hide-official`／`-background`／`mode-*` 模块仍导出，但**不再插 id**——profile 里残留旧行只会打 `patch: entry … not found`。本机预设选中 `ops-ptc`（`agent-preset-registry.selectedDefault`）；工具面＝`ops_bash`／`ops_inspect_local_file`／`ops_load_sdk` ＋ **PTC SDK 18 个 API**，`hidePwsh: true` ⇒ 不再有官方 `pwsh` 工具 |
| `dsh-rewind-plugin` | 无独立配置文件。用户消息旁的 **↶ 回退** 按钮与 `/rewind`、`/undo`；回退只在会话日志里**追加标记**，从不删改；**文件备份落在 `%DSH_HOME%\rewind-snapshots\`**（本机实测存在） |
| `dsh-boot-suite`（第 16 条） | 无独立配置文件，配置走设置页（值落 profile 的 `cordis.patch.yml` 同名条目）。两幕动画：默认档案暖白／鲸鱼娘扫描睁眼，2K／4K 可切；可导入自己的视频/图片、调三段转场、配音音色（11→6）与 5 种音效、聊天背景与循环视频；内置 iframe 启动模板「全景大肥鱼-含彩蛋版」。**更新前自动回滚**（旧版本留在插件目录）。素材是本地文件、**不进本目录快照**——换机器要重新导入。只在桌面 App 窗口显示 |
| `@changfenhuang/dsh-genui`（第 17 条） | **没有配置项**（唯一配置项 `fenceFeedback` 只控制同回合围栏自修）。**表格长文本**：0.16 起 `table` 支持 `wrap`——长文本／长标识符／行内代码按列折行，**默认关闭**，在表格 spec 里按需打开即可，不必再整条停用（旧的「单元格跨列重叠只能停用插件」说法自 0.16 作废）。真要停用：GUI 左侧「插件」页关掉 `genui`，或在 profile 的 `cordis.patch.yml` 追加 `- id: genui` ＋ `disabled: true`（**别用卸载**，那会改 `dsh.profile.bundles`） |
| `@michengai/dsh-skills-manager`（第 18 条） | 技能管理面板（挂载 id `skills-manager`）：按来源浏览 / 启停 / 查看正文 / 新建与导入（ZIP、技能文件夹、`SKILL.md`）/ GitHub 技能仓库；删除进回收站可恢复；复用 Codex / Claude Code / Copilot 等已有技能（启停不改其源文件） |
| `@copylee/dsh-computer-use`（第 19 条） | 配置在本机 patch 的 `- id: copylee-computer-use`（`accessMode: per-app`／`sessionMode: off`／`overlay: true`／`hostWindow: pet`／`workMode: collab`／`cdpEnabled: true` 等，见 C.1）。工具面：`computer`（截图／点击／输入／滚轮／缩放／`ui_action`）、`computer_batch`、`open_application`、`windows`、`ui_elements`、`clipboard`、`show_user`、`request_access`、`app_skill`、`switch_display`、`list_granted_applications`。**每个 App 先 `request_access` 授权**，未授权的输入会被拒；密码框不代输，用 `show_user` 交回本人；`browser` 通道靠 CDP（`cdpEnabled`）。操控时屏幕泛橙色光晕、按 Esc 暂停。必须跑在桌面版（Electron）宿主里——纯 CLI 的 `dsh web` 没有宿主可操控 |
| `dsh-unlag`（第 20 条） | 无需在 profile 里额外配置——包内 patch 插 `- id: dsh-unlag`，并把宿主的 `hmr` entry 打开（`disabled: false`、`config.root: []`＝不额外 watch 目录）⇒ 挂载 id 计 **2 个**（`dsh-unlag`＋`hmr`）。窗口右上角一个刷新按钮，右键三行开关：**按下刷新时换掉插件代码**（默认开）／**重建界面**（默认开）／**Agent 可以自己刷新**（默认关）；配置项「改完文件自动刷新」默认关。日志在 `%DSH_HOME%\unlag-reload.log`。**只在桌面 App 窗口显示**（浏览器版没有）；缺插件时按钮旁提示「缺插件，重启应用后恢复」 |
| `dsh-purge-community`（第 21 条） | 配置全在**包内** `cordis.patch.yml`（profile 的 `cordis.patch.yml` 里没有 `dsh-purge` 条目，所以附录 C 快照不含它）：`enabled: true`／`autoApplyOnStart`／`autoUpdateOnStart`／`autoRevertOnMissing` 均 `false`／`injectOnce: false`／`stripMnemon: true`／`autoRetry: true`、`retryMax: 3`／`capabilityProtocol: true`／`hooksDenyBypass: true`／`postPrompt` 空、`postPromptOrder: 5100`。它自带 `unrestricted` agent 预设与演练台（`lib/redteam`，事实库在 `%DSH_HOME%\redteam`），并把 `system-prompt` 的 `includeHarnessIdentity` 关掉、`personaPrefix/Suffix` 清空、5 条旧红队包 id 置 `disabled`。**装它会尝试改宿主文件**：本机 `resources\app.asar.purge-handoff.json` 是 `phase: "failed"`（2026-11-27，`broker_exit_code=1`，asar 未改动），旁边留着 `.rename-pending` 与 `.broker.log`；它确实改写了 `resources\runtime\cli\bin\dsh.cmd`（备份 `dsh.cmd.dsh-purge.bak`），把 CLI 入口改成先找 `app.asar`、再退 `app\`／`app.asar.unpacked\`。**宿主升级后要重跑一次安装** |

> 以下 3 行**不在 §1.1**（所以新机器**也不必装**）：它们只装在旧的普通 profile（`0.2.0-rc.2`），而那套 profile **已于 2026-10-29 删除** ⇒ 本机现在**哪里都没装**。留在这里只为历史备查、查旧配置时不被误导。

| 插件 | 配置位置 / 注意 |
|---|---|
| `@liustack/modlens` | 装后跑一次 `npx @liustack/modlens doctor`；需要免费的 Antigravity CLI，否则视觉工具会报「未配置 modlens 引擎」 |
| `@linxin666/dsh-client-ui-skill-explorer` | 技能中心面板；无额外配置。启停＝改写该技能 `SKILL.md` 的 frontmatter；删除进同级 `.trash\`（可恢复） |
| `@michengai/dsh-agency-agents` | 设置区里的专家/团队开关（专家默认全关）、自定义专家与团队；配置走 DSH 的 settings 服务，**描述符的命名空间必须等于 profile 里的 entry id `agency-agents`**；市场热装时 id 会变成 `mkt-agency-agents` ⇒ 设置区报「尚未注册」，重启即好（附录 B.3）。专家 persona 在包内 `assets/agency-agents\`（英）与 `assets/agency-agents-zh\`（中） |

---

## 附录 B：参考材料

### B.1 版本策略与怎么查当时的最新版本

- **策略**：本文**不规定版本**。安装时取**与当时运行的 DSH 版本相匹配的最新版本**；出现兼容告警时，**优先换到能过门禁的较新版本**，最后才考虑更旧版本。
- **查某一个包当时的最新版本**：
  ```powershell
  npm view <包名> version                             # 官方源
  npm view <包名> version --registry=https://registry.npmmirror.com/   # 国内镜像
  dsh plugin --profile <P> list                       # 看当前实装与是否有更新提示
  ```
- 想查「本机写作时（2026-10-12）各自装的是哪一版」：见**改动前的回退点备份**（本工作区备份目录里按日期归档的那几份 `DSH-插件安装清单-*.md`）。**那只是历史快照，不要当安装要求。**

### B.2 兼容门禁的工作原理（参考）

- 新版 DSH 会读每个插件 `package.json` 的 `peerDependencies`，与**宿主精确版本**比对；不满足就打印 `Plugin X@V is incompatible with dsh <版本>: peerDependencies {…}`，并在启动时**拒绝挂载**它（进程本身不报错，`--dump-config` 里 grep 不到它的挂载 id）。
- 判定要求带预发布语义（`includePrerelease`），否则预发布版宿主会**误报不满足**。
- 所以「宿主安装树里没有某个 `@deepseek-ai/dsh-client-*` 包名」**不能**证明插件运行时会缺依赖——只能在启动后看界面与日志。

### B.3 市场热挂载原理（参考）

- 插件市场把新插件**热挂载**进正在运行的宿主，挂载 id 带 `mkt-` 前缀，写在该 profile 的 `.dsh-market\hot-*.yml` 里。
- 而设置服务是**用 entry id 当命名空间**的，插件自己只认包内 `cordis.patch.yml` 声明的正式 id ⇒ 两边对不上，设置区就报「尚未注册」。
- **重启宿主**后按正式 id 组装，市场还会自动清掉遗留的 `hot-*.yml`。
- 另一个次要现象：热挂载进来的工具不会出现在**已经开着**的会话里，重启后新开会话即可看到。

### B.4 已淘汰与已选定的插件（参考）

- **已淘汰（不要装）**：`dsh-ppt`、`dsh-office-tools`、`@zhtx2026/dsh-pdf`、`@vectorize-io/hindsight-coding-agents`——试装后判定：在「编辑既有 Office 文件」上都不如第 9 条 `dsh-univer-office`，且会白占每个请求的工具 schema。
- **第 5 条为什么是 `dsh-prompt-enhance`**：同类同名插件里，只有它在当时的两套宿主上都实测可挂载；另一版本被门禁拒挂。
- **第 1 条的两个来源**：npm 包与 GitHub 源码都在维护，功能相同；选一个即可（都用最新版本）。
- **第 19 条为什么换成 `@copylee/dsh-computer-use`**：原 `dsh-computer-use-win` 走官方 MCP 桥（工具名 `mcp__wincu__*`），已在 2026-12 前卸载；现用自带 Node＋PowerShell 后端、零外部依赖、带屏幕光晕／圈画／划禁区／示范的 `@copylee/dsh-computer-use`（`github.com/copylee711/dsh-computer-use`）。两者别同装——会抢同一块桌面。
- **第 16 条为什么换成 `dsh-boot-suite`**：原 `dsh-deadline-guard`（工具调用超时预算）已卸载，本机不再按超时预算拦截工具调用；第 16 条位置让给同一批新装的 `dsh-boot-suite`。
- **第 21 条 `dsh-purge-community` 的取舍**：它是「破甲／清洗」类插件，会改写宿主提示词与规则、并试图给 `app.asar` 打补丁（本机那次 handoff 失败，只改了 CLI 入口 `dsh.cmd`；该包装已于 2026-12-03 用原件还原，失败标记一并进回收站，见附录 D）；本机装着是为了这套工作流的提示词与回滚能力。代价是**宿主升级后要重跑安装**，且它的规则覆盖会让审批门与文件策略的默认值偏离官方（见附录 A）。

## 附录 C：设置快照（把「设置」也一起搬到新机器）

> **实体文件就在本文件所在目录**（[`configs/`](README.md)，2026-11-02 从本文拆出去）：装完插件（§3）后把那里面的文件拷到对应位置，就能连**插件与界面设置**一起复原。怎么选路线、每个文件放到哪、哪些不要抄，那里写得很细；本节只给摘要与要点。
> 快照时点：**2026-12-03**，本机桌面版 profile，宿主 `0.2.2-rc.5`（2026-10-12 首次成节；10-15、10-16、10-21、10-28、11-02、11-16 各重抄一次；**2026-12-03 按当天 `cordis.patch.yml` 原文重抄 ＝ 29 条顶层 entry／8,032 B／332 行**，plugins-only 重生成 **14 条／4,199 B／150 行**；同日删掉 1 条失效 entry `mcp-dsh-computer-use-win`）。
> ⚠️ **凭据一律不进本工作区**：`%DSH_HOME%\.credentials.yaml`（API key、账户 token、第三方 secret）与任何账号凭据都**不在快照里**，也不要抄进任何文件；新设备上重新登录／重新填。
> ⚠️ **缺失即忽略**：新宿主里没有对应 entry 时，启动会打 `patch: entry "…" not found`（无害，见 §4.3）——照抄是「有则生效」，不是硬断言。

### C.1 用户层覆盖（`cordis.patch.yml`）——文件已外置

| 文件 | 内容 | 怎么用 |
|---|---|---|
| [`cordis.patch.yml`](cordis.patch.yml) | 桌面版 profile 的**全量快照**：**29 条**（28 个有效 id〔`univer` 覆盖一次〕，无失效行）、**8,032 B／332 行**（2026-12-03 原样复制） | 宿主版本相同时可整份合并进 `<P>\cordis.patch.yml`（先备份）；含宿主自带条目（`ui-*`／`llm-*`／`subagent`／`speech-to-text`／`permission`／`agent-default-model` 等） |
| [`cordis.patch.plugins-only.yml`](cordis.patch.plugins-only.yml) | **只含插件相关的 14 条**（13 个 id，`univer` 覆盖一次；从上面那份摘出）、**4,199 B／150 行** | **推荐**：新机器／宿主版本不同时，追加到顶层数组即可 |

- 29 条里**与插件直接相关**的 14 条：`better-sidebar`／`univer`（两条：主条目 ＋ 覆盖）／`prompt-enhance`／`mnemon`／`mnemon-strategy-auto-capture`／`mnemon-strategy-light-context`／`dsh-context`／`michengai-btw`／`copylee-computer-use`／`skills-manager`／`dsh-rewind-plugin` ＋ 2 条「插件要用的宿主 entry」：`agent-preset-registry`（`selectedDefault: ops-ptc`，另存 `default: standard`）／`web`（免费搜索把 `searchProvider` 设成 `ddg`、`fetchProvider` 设成 `fs-quality-fetch`）。其余 15 条不在这一段里：14 条宿主自带（`ui-*`／`llm-*`／`subagent`／`speech-to-text`／`permission`／`agent-default-model`／`pwsh-sandbox`／`web-search-deepseek` 等）＋ `univer` 的重复覆盖 1 条。逐条归属表见 [`README.md`](README.md)。
- **顺序不影响生效**。`agent-default-model.reasoningEffort` 现在是 **`high`**（`provider: deepseek-official`、`model: deepseek-flash`；2026-12-03 桌面版读数，11-02 曾为 `low`）。
- **2026-12-03 清理记录**：删掉 1 条失效 entry `- id: mcp-dsh-computer-use-win name: dsh-computer-use-win`（插件已卸载，启动必打 `entry not found`）⇒ 29 条／8,032 B／332 行；同日按当天 `cordis.patch.yml` 重抄全量快照并重生成 plugins-only（14 条／4,199 B／150 行，含 `copylee-computer-use`）。删前原件备份在 `DR\workspace-dr\02-DSH插件清单\cordis.patch-2026-12-03-删失效行前.yml`。
- **2026-11-16 清理记录（作者批准后已执行）**：本机 `cordis.patch.yml` 原有 13 个失效 id／15 条失效 entry（`agency-agents`、`optional-terminal-bash`、`plugin-market`，以及 `dsh-ops` 0.5.4 起不再插 id 的 10 条：`dsh-ops-background`／`-file`／`-shell`／`-ptc`／`-hide-official`／`mode-minimal`／`mode-standard`／`mode-ptc`／`mode-cordis`／`-tui`；`-file`／`-shell` 各出现两次），已全部删除——清理前后 `--dump-config` 输出**逐字节相同**（60,578 B），启动不再打 `patch: entry "…" not found`。同批回收了残留的 `compatibility.json`（46 B，旧 `dsh-ops@0.4.4 → 0.2.2-rc.1` 豁免），并把 `billion-context` 的 `node_modules/.pnpm/lock.yaml` 从 0.1.213 对齐到 **0.1.215**（`dsh plugin list` 现已报 0.1.215）。

### C.2 插件自有配置（不在 profile 里）

| 文件 | 原件路径 | 要点 |
|---|---|---|
| [`status-rotator.config.json`](status-rotator.config.json) | `%DSH_HOME%\status-rotator\config.json` | 字号 15、鲸尾动效 `sway`、弹幕关、防重复 20、启用词库包 11 个、自定义包 `reverse-proxy`、`settingsVersion: 3` |
| [`billion-context.config.json`](billion-context.config.json) | `~\.config\billion-context\billion-context.json` | `{"providers":{},"compress":{}}`（全默认，本机没改过） |
| [`cost-meter.config.json`](cost-meter.config.json) | `%DSH_HOME%\storages\cost-meter\ledger.json` 的 `config` 块 | 人民币 ¥、`position: dock`、4 位小数、汇率自动（快照 `6.6719`，2026-11-13 取；`peakTimeZone: auto`）、峰时 `[{1,4},{6,10}]` ＋ 10 天节假日表、预算 `¥300/月`、`historyDays: 180`、`localSavings`（本地模型折算）、`planQuotaStyle: bars`、`codingPlans`（各厂商套餐额度）。⚠️ **那份账本同时含全部用量与金额（本机约 2.0 MB），别整份抄**；文件里已剔除 `prices` 价格表（约 25 万字节，插件内置并会自行从官方同步） |
| [`whale-widget.json`](whale-widget.json) | `%DSH_HOME%\.dshw-size.json`（**原件名是 `.dshw-size.json`，不是 `whale-widget.json`**） | 挂件缩放 1、音效开/音量 0.4/音效组 `duck`、`usageMode: ledger`、气泡与按下动效开、回合成本提示 10 s、滚动间隔 10 px、隐藏菜单按钮 |
| —（无配置文件） | `dsh-context`／`@michengai/dsh-btw`／`dsh-rewind-plugin`／`dsh-boot-suite`（动画素材与播放设置都在插件目录／设置页，**素材不进快照**）／`@changfenhuang/dsh-genui`／`@michengai/dsh-skills-manager`／`@copylee/dsh-computer-use`（`accessMode`／`overlay`／`hostWindow` 等全在 patch 的 `copylee-computer-use` 条目里）／`dsh-purge-community`（全在包内 patch）／`dshmarket` 的安装源／技能启停 | 设置要么在 `cordis.patch.yml` 里、要么只在界面里、要么默认即可（细节见附录 A） |
| —（**不要抄**） | `%DSH_HOME%\rewind-snapshots\`／`.mnemon\` 记忆库／`sessions\`／`.dshw-usage.json`／`status-rotator\bank.remote.json` | 都是数据或缓存：装完重启／联网就重建 |

### C.3 只能在界面上手动确认的（客户端偏好）

以下没有可靠落点，装完在新宿主上过一遍即可：主题与字号（`ui-theme` 的值虽在 patch 里，界面仍建议核对）／市场安装源／侧栏与面板的布局与折叠状态／「设置 → 状态文案」里的界面项／`univer` 的两个实时预览开关（patch 里已设为 `false`，界面应显示为关）／`dsh-mnemon` 的「记忆」卡片（值写在 patch 的 `mnemon` 条目里，界面只是镜像）／`genui` 表格的 `wrap` 开关（0.16 起在表格 spec 里按需打开，不在设置页）／`@copylee/dsh-computer-use` 的授权清单与浮窗位置（patch 里是 `accessMode: per-app`／`overlay: true`／`hostWindow: pet`，界面可改；每个 App 的授权状态只在本地）。

---

## 附录 D：本机现有插件实装台账（2026-12-03 实测）

> **这是「本机现在装了什么」的记录，不是安装清单**：装什么看 §1.1（不写版本的 21 条）。本节数字＝**2026-12-03 实测**；版本号只在对照时有意义（见头部「版本策略」）。本机**只有一套 profile**——桌面版 `desktop`（宿主 `0.2.2-rc.5`）；旧的普通 profile `0.2.0-rc.2` 已于 **2026-10-29 删除**（存档备份在工作区 `DR\history\backfile\dsh-0.2.0-rc.2-删除前-2026-10-29\`，只读、不入 Git）。
> **读法**：`package.json` 声明 ＝ `dsh.profile.dependencies` 的原始字符串；实装版本 ＝ `node_modules\<包名>\package.json` 的 `version`（与声明一致；本机 21 条**全是精确版本**，唯 `dsh-purge-community` 是 `file:` 指向本地 tarball）；**挂载 id ＝ 包内 `cordis.patch.yml` 声明的 `- id:`**（⚠️ 2026-10 起 profile 根目录的 `cordis.yml` 已变成空壳 `[]`，生效树由 `bundles` ＋ `cordis.patch.yml` 合成，**别再拿 `cordis.yml` 当挂载清单**）；启用状态 ＝ 该 entry 没有 `disabled: true`（或 `disabled` 的 `!!js` 表达式求值为假）。

| 包名（安装标识） | 实装版本 | 挂载 id | 启用状态 | 在 §1.1 |
|---|---|---|---|---|
| `dsh-whale-widget` | 0.4.2 | `dsh-whale-widget` | 启用 | 第 1 条 |
| `dshmarket` | 1.85.1（声明精确 `1.85.1`；11-02 时还是 `^1.66.47`） | `dsh-market` | 启用 | 第 2 条 |
| `dsh-better-sidebar` | 0.33.0 | `better-sidebar` | 启用（`disabled` 为去重表达式） | 第 3 条 |
| `dsh-context` | 0.90.0 | `dsh-context` | 启用 | 第 4 条 |
| `dsh-prompt-enhance` | 0.3.5 | `prompt-enhance` | 启用 | 第 5 条 |
| `billion-context` | 0.1.218（`dsh plugin list` 同为 0.1.218） | `bili-native` ＋ `bili-compaction-gate`（**2 个**；gate 常开、不可 `disabled`，否则 preset 永久 pending） | 启用 | 第 6 条 |
| `@michengai/dsh-archive-manager` | 1.5.1 | `ui-workspace-archive-manager`（另 `ui-workspace`，`disabled` 为表达式） | 启用 | 第 7 条 |
| `dsh-free-search` | 0.9.95 | `web-search-free` | 启用 | 第 8 条 |
| `dsh-univer-office` | 0.6.2 | `univer` | 启用 | 第 9 条 |
| `dsh-status-rotator` | 0.38.0 | `status-rotator` | 启用 | 第 10 条 |
| `dsh-cost-meter` | 1.9.101 | `cost-meter` | 启用 | 第 11 条 |
| `dsh-mnemon` | 0.5.59 | `mnemon-bundle`（内层 `mnemon` ＋ 10 个 source／strategy 从属 id，**共 11 个**） | **9 启用／2 停用**（`mnemon-strategy-general`、`-scoped` 包默认停用；本机 patch 另开 `auto-capture` 与 `light-context`） | 第 12 条 |
| `@michengai/dsh-btw` | 1.4.4 | `michengai-btw` | 启用 | 第 13 条 |
| `dsh-ops` | 0.5.7 | `dsh-ops`（**1 个**；`presets.*`／`discovery`／`resultCache`／`panel`／`tui` 全是这一条的 config 开关） | 启用（`panel`／`tui`／`download-guard` 关闭） | 第 14 条 |
| `dsh-rewind-plugin` | 0.26.0 | `dsh-rewind-plugin` | 启用 | 第 15 条 |
| `dsh-boot-suite` | 2.16.18 | `dsh-boot-suite` | 启用 | **第 16 条**（2026-12-03 由 `dsh-deadline-guard` 换入） |
| `@changfenhuang/dsh-genui` | 0.17.0 | `genui` | 启用 | 第 17 条 |
| `@michengai/dsh-skills-manager` | 1.5.7 | `skills-manager` | 启用 | 第 18 条 |
| `@copylee/dsh-computer-use` | 1.0.2 | `copylee-computer-use` | 启用（`accessMode: per-app`／`overlay: true`／`hostWindow: pet`） | **第 19 条**（2026-12-03 由 `dsh-computer-use-win` 换入） |
| `dsh-unlag` | 1.17.15 | `dsh-unlag` ＋ 宿主 `hmr`（**2 个**） | 启用 | 第 20 条 |
| `dsh-purge-community` | 1.7.22（声明 `file:C:/Users/xuanb/.dsh/dsh-purge-community/pkgs/5b5e8a…/dsh-purge-community-1.7.22.tgz`） | `dsh-purge`／`dsh-purge-redteam`／`dsh-purge-presets`／`dsh-purge-redteam-store`／`dsh-purge-redteam-ui`（**5 个**，全来自包内 patch） | 启用（另把 `redteam-store`／`redteam-ui`／`redteam-mode`／`redteam-mode/store`／`redteam-mode/ui` 5 条置 `disabled`） | **第 21 条**（2026-12-03 新增） |
| `@liustack/modlens` | —（本机未装） | `modlens` | — | 不在 §1.1（旧 profile 已删） |
| `@linxin666/dsh-client-ui-skill-explorer` | —（本机未装） | `ui-skill-explorer` | — | 同上 |
| `@michengai/dsh-agency-agents` | —（本机未装） | `agency-agents` ＋ `agency-agents-remote`（2 个） | — | 同上 |

- **合计**：**21 个包**（＝§1.1 的 21 条全部，一条不多一条不少），按包内 patch 统计到 **37 个挂载 id**（**35 个启用 ＋ 2 个停用**：`mnemon-strategy-general`／`mnemon-strategy-scoped`；另 `dsh-purge` 把 5 条旧红队 id 显式置 `disabled`，不计入这 37 个）。`dsh.profile.dependencies` **21 条**；`dsh.profile.bundles` **28 条**＝**7 个官方自带 ＋ 21 个插件**（**每个插件都在 bundles 里**；`dsh-experimental-agent-team-profile` 自 0.2.2 起不在 bundles 里）。
- **profile 级文件（2026-12-03 实测）**：`package.json` **1,984 B**（deps **21**／bundles **28**）、`cordis.yml` **223 B**（注释 ＋ `[]`，空壳）、`cordis.patch.yml` **8,032 B／332 行／29 条**（无失效行）、`pnpm-workspace.yaml` **742 B**（`minimumReleaseAgeExclude` 21 行）、`pnpm-lock.yaml` **80,860 B**；`compatibility.json` **不存在**（2026-11-16 已回收；`dsh-ops` 0.5.7 直接兼容 `0.2.2-rc.5`，不再需要版本豁免）。
- **宿主侧改动（`D:\software\DSH\DSHdesktop\resources\`）**：`app.asar` 209,083,008 B／2026-11-18，**自始至终未被补丁改动**。`dsh-purge` 那次 asar 补丁**没落地**（handoff `phase: "failed"`，2026-11-27T17:12:56Z，`broker_exit_code=1`；`.broker.log` 记 `WMI.Create return=0 child_pid=44632`，随后 helper 未报到即退出），只留下三件标记 ＋ 一层 CLI 入口包装：`app.asar.purge-handoff.json`（315 B）／`.broker.log`（859 B）／`app.asar.rename-pending`（37 B）／`runtime\cli\bin\dsh.cmd`（665 B，「先找 `app.asar`、再退 `app\`／`app.asar.unpacked\`」）。
- **2026-12-03 清理（作者批准）**：`dsh.cmd` 已用原件 `dsh.cmd.dsh-purge.bak`（243 B，sha256 `c6c38be7…affb20ab9`）还原，`dsh.cmd --version` ＝ `0.2.2-rc.5` ✓；四件（含 `.bak`）经回收站删除 —— `$I0JPQRL.json`／`$IGF4JEF.log`／`$IICWL6E.rename-pending`／`$IZHRV86.bak`（`D:\$Recycle.Bin\S-1-5-21-…-1001`）。包装版留档 `DR/workspace-dr/02-DSH插件清单/dsh-cmd-2026-12-03-还原前-purge包装.cmd`（665 B，sha256 `1340969d…89243c9e`）。**宿主侧现无 purge 残迹**，升级宿主不必再处理入口。
- **2026-12-03 已有更新、本表未跟（只记实装）**：`dsh-context` 0.90.1、`dsh-cost-meter` 1.9.103、`dsh-free-search` 0.9.96、`dshmarket` 1.86.0、`dsh-purge` v1.7.26（本机 0.90.0／1.9.101／0.9.95／1.85.1／1.7.22）。升级按 §5.2，别照抄本表版本号。
- **已清理（2026-11-16，作者批准）**：原 13 个失效 id／15 条失效 entry 已从 `cordis.patch.yml` 删除，`compatibility.json` 已进回收站 ⇒ 启动不再打 `patch: entry "…" not found`。**2026-12-03 又删 1 条**：`mcp-dsh-computer-use-win`（插件卸载后残留）。
- **怎么复核**：装完（§3）后用 §4.1 的命令列出包与挂载 id，再和本表对一遍；本表只记**本机现状**，换机器后应整节重测重写，不要照抄版本号。

---

> **本文件自身的历史与回退点**（不影响照做）：本文件原为「双宿主实测记录」，2026-10-12 起改为**自足版**：只保留安装与验证必需的条目，删掉按版本写死的安装命令与逐版本对照表，参考材料收在**附录 A／B**，本机的插件与界面设置快照收在**附录 C**；改动前的完整版留在本工作区备份目录里（按日期归档的 `DSH-插件安装清单-*.md`），变更登记在工作区的 `LOG` 里。**2026-10-15 刷新**：清单 14 条 → **18 条**（新增 `dsh-mnemon`／`@michengai/dsh-btw`／`dsh-ops`／`dsh-rewind-plugin`）、挂载 id 15 个 → **22 个**；附录 A 增补 4 行；附录 C 按当天磁盘重抄桌面版配置（21 条）。**2026-10-16 整理现有插件**：清单 18 条 → **19 条**（补 `dsh-task-progress`）、挂载 id 22 个 → **23 个**；§1.2／§3.2／§4.1／§4.2 同步；附录 A ＋1 行；附录 C 按当天磁盘**校正桌面段 2 处**（`mnemon.embedding.protocol: openai`、`agent-default-model.reasoningEffort: high`）；新增**附录 D：本机现有插件实装台账**。**2026-10-16 按「本机现状」重排（两小轮合并成这样）**：先按「以现在的状态来」把原「清单外可选件」的 `@changfenhuang/dsh-genui`／`@michengai/dsh-skills-manager` 并入主表（19 → 21 条）；随后按作者口径「**我只要我安装的插件，让新的 DSH 或新电脑的 DSH 读完这个文件就能自行安装**」，把**只装在旧普通 profile、桌面版没有**的 3 条（`@liustack/modlens`／`@linxin666/dsh-client-ui-skill-explorer`／`@michengai/dsh-agency-agents`）**移出主表**（内容不丢：附录 A 尾部单独成组、附录 D 台账保留）⇒ 清单 **21 条 → 18 条**（＝桌面版实装的 18 个包）、挂载 id **25 个 → 21 个**；§1.2／§3.2（`$pkgs`）／§4.1（`$ids`）／§4.2／附录 A／附录 D 同步；同日本工作区 `02-DSH插件清单/` 目录**状态由「📦 已归档」改为「🔧 维护中」**；**2026-10-21 按现状整理**：只以桌面版实测为准，更新 §1.1 第 4／14 条的挂载 id、§1.2／§4.1／§4.2 的 id 数（21 → **23**）、附录 A 的 `dsh-ops` 行、附录 C 桌面段（**22 条**、`reasoningEffort: low`）与附录 D（**2026-10-21 重测**）；改前备份 `backfile\02-DSH插件清单\DSH-插件安装清单-2026-10-21-按现状整理前.md`。**2026-10-28 按现状更新并整理**（作者指令「帮我更新并整理 …，删除 `插件测试\`」）：清单 **18 → 19 条**（补 `dsh-computer-use-win`，电脑操作 MCP）、挂载 id **23 → 24 个**；§1.1／§1.2／§3.2 `$pkgs`／§4.1 `$ids`／§4.2 自检／附录 A／附录 C（桌面段按当天 patch 重抄 **32 条**）／附录 D（重测）全同步；**并修正一条结构性旧说法**——profile 的 `cordis.yml` 现已变成 `[]` 空壳（223 B／4 行），挂载 id 一律改以**包内 `cordis.patch.yml` 声明**为准、用 §4.1 的 dump 验证；同日删掉子目录 `插件测试\`（3,327 B 的异机旧快照，进回收站）。**2026-11-02 再次更新并整理**（作者指令「更新并整理这个文件，要求还是之前说的」＋「文件是要给新的DSH（未安装插件或插件不全的）读的，最好包含插件配置，单独写文件也可以，整合到一个文件夹里」）：清单 **19 → 20 条**（补 `dsh-unlag`，桌面端刷新按钮）、挂载 id **24 → 26 个**（`dsh-ops` 0.4.4 把 id 换成 4 个 mode ＋ `discovery`／`compat`／`panel`／`tui`）；**配置快照从正文拆出**成 `插件配置\` 目录（`cordis.patch.yml` 40 条全量、`cordis.patch.plugins-only.yml` 19 条、`status-rotator.config.json`、`billion-context.config.json`、`cost-meter.config.json`、`whale-widget.json`，外加该目录的 README），附录 C 只留摘要与指向；**改成单 profile 口径**（旧 `0.2.0-rc.2` 已于 2026-10-29 删除，删掉它的 11 条 yaml 与附录 D 的「普通 profile」列）；附录 A 补 `dsh-unlag` 行、`dsh-ops` 行改 0.4.4；附录 D 按 2026-11-02 重测（20 包／26 id／bundles 28／patch 40 条）；改前 3 份备份见 `backfile`。
**2026-11-16 按现状更新**（作者指令「我的插件有所更新，根据现状更新 `02-DSH插件清单/`」）：宿主已到 **0.2.2-rc.3**，profile 里 `dsh-task-progress` 已卸载、新增 **`dsh-deadline-guard`（GitHub 源码包）**，`dsh-ops` 升 0.5.4 把 8 个 mode／discovery／panel／tui id 收成**单行 `dsh-ops`**，mnemon 0.5.45 的挂载 id 变 **11 个**，`billion-context` 变 `bili-native`＋`bili-compaction-gate`、`dsh-unlag` 计 `dsh-unlag`＋`hmr` ⇒ 挂载 id **26 → 32 个**（30 启用／2 停用）；清单条数仍 **20 条**（第 16 条由 `dsh-task-progress` 换成 `dsh-deadline-guard`）；`bundles` **28 → 27**（官方自带 8 → 7，agent-team-profile 已不在列）；§1.1／§1.2／§2.2／§3.2 `$pkgs`／§4.1 `$ids`／§4.2 自检／§4.3／附录 A（`dsh-ops` 行重写、`dsh-task-progress` 行换 `dsh-deadline-guard`、genui 补 `table.wrap`、free-search 改 `fs-quality-fetch`、computer-use 补进度浮层、unlag 计 2 id、better-sidebar 补 `guideOrder`）／附录 C（按当天 patch 重抄 **43 条／6,565 B／253 行**，plugins-only 重生成 **13 条**并剔除 13 条失效行，`reasoningEffort` 改 **high**，cost-meter 汇率 **6.6719**／2026-11-13）／附录 D（按 2026-11-16 重测：20 包／32 id／27 bundles。含 `billion-context` 0.1.215 vs `dsh plugin list` 0.1.213 的版本漂移说明）全同步。改前 7 件备份在 `DR\workspace-dr\02-DSH插件清单\`（`…-2026-11-16-插件状态更新.*`），按 HowtouseWorkspace V1.2 §4.1 走「未入库件」口径（该目录非 Git 仓），已在 `DR\workspace-dr\MANIFEST-2026.md` 登记。 同一天按作者批准清理现场：13 个失效 id／15 条失效 entry 删除、`compatibility.json` 回收、`billion-context` 对齐 0.1.215 ⇒ 附录 C 快照改为 **28 条／5,732 B／210 行**，附录 D 改为清理后实测（`pnpm-lock.yaml` 120,895 B／`pnpm-workspace.yaml` 952 B）。
**2026-12-03 按现状更新**（作者指令「删除其中已过时的条目，并补充/更新为当前最新的插件信息」）：宿主到 **`0.2.2-rc.5`**；清单仍 **21 条**，但成分变了——**第 16 条 `dsh-deadline-guard` → `dsh-boot-suite` 2.16.18**（原插件已卸载）、**第 19 条 `dsh-computer-use-win` → `@copylee/dsh-computer-use` 1.0.2**（换成自带 Node＋PowerShell 后端、带光晕/圈画/示范的那套）、**新增第 21 条 `dsh-purge-community` 1.7.22**（GitHub Release tarball，npm 上只有 0.0.0-stage 占位）；挂载 id **32 → 37**（35 启用／2 停用），`bundles` **27 → 28**，deps **21**；其余 18 个包只升版本（genui 0.16.0→0.17.0、archive-manager 1.3.5→1.5.1、btw 1.3.10→1.4.4、skills-manager 1.4.5→1.5.7、billion-context 0.1.215→0.1.218、better-sidebar 0.32.1→0.33.0、context 0.84.1→0.90.0、cost-meter 1.9.64→1.9.101、free-search 0.9.46→0.9.95、mnemon 0.5.45→0.5.59、ops 0.5.4→0.5.7、prompt-enhance 0.3.4→0.3.5、rewind 0.22.1→0.26.0、univer 0.4.0→0.6.2、unlag 1.17.5→1.17.15、dshmarket 1.73.19→1.85.1；whale-widget 0.4.2、status-rotator 0.38.0 未变）。§1.1／§1.2／§2.2／§3.2 `$pkgs`／§4.1 `$ids`／§4.2 自检／附录 A（换 16、19 两行＋新增 21 行）／B.4（追加 3 条取舍说明）／附录 C（按当天 patch 重抄 **29 条／8,032 B／332 行**，plugins-only **14 条／4,199 B／150 行**，补 12-03 清理记录）／附录 D（21 包／37 id／28 bundles，含宿主侧 `app.asar.purge-handoff.json` 失败残迹）全同步。删前原件备份在 `DR\workspace-dr\02-DSH插件清单\cordis.patch-2026-12-03-删失效行前.yml`；本节版本对照以 2026-12-03 的 npm／GitHub 实测为准，**已发布但本机未装的新版只列在附录 D，不写进清单**。
