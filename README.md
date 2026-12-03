# DSH 插件安装清单（`02-DSH插件清单/`）

> **定位**：记录**本机 DSH（agent harness）自身装了什么插件、怎么装、怎么验** —— 21 个插件的包名与挂载 id、安装命令、验证方法、踩过的坑，供换机器或升版本时照做。**权威内容是原文 [`插件配置/DSH-插件安装清单.md`](插件配置/DSH-插件安装清单.md)**：自足可执行，只拿它一个文件就能装完并自验，且**不规定版本**（装时取与当时运行版本相匹配的最新版）。本 README 只做导读与导航，不复制原文数据。
> **状态**：**维护中**（2026-10-16 由「已归档」改）。单 profile 口径 —— 本机只剩桌面版 `desktop`。
> **入口**：[装插件](插件配置/DSH-插件安装清单.md)｜[连设置一起搬](插件配置/README.md)
> **数字口径**：本文件**不登记**件数、字节与体积（每天都在动，登记就得重算）；要现行值现测，历史实测值见 `../log/`。
> **冲突时的优先级**：磁盘现状 ＞ 本 README ＞ 工作区根 [README](../README.md)；**安装事实以原文为准**。

## 本文导航

- [1. 这个目录是什么](#1-这个目录是什么)
- [2. 现状](#2-现状)
- [3. 目录里有什么](#3-目录里有什么)
- [4. 怎么用](#4-怎么用)
- [5. 与其它目录的关系](#5-与其它目录的关系)
- [6. 变更记录](#6-变更记录)

## 1. 这个目录是什么

`02-DSH插件清单/` 是工作区里**独立的、与业务无关的运维记录目录**，回答四件事：

- **装了什么**：**21 个第三方插件**（安装标识、来源仓库、`--dump-config` 挂载 id、用途）—— 即本机桌面版 profile 现在真实装着的 21 个包；只装在旧普通 profile 的 `@liustack/modlens`／`@linxin666/dsh-client-ui-skill-explorer`／`@michengai/dsh-agency-agents` 留在附录 A 尾部，**不在主表**。
- **怎么装**：平台与宿主前提 ＋ 5 项前置（含第 9 条必须的 Chrome）＋ **一段只写包名的安装循环**（不写版本）＋ 装完必做。
- **为什么这么装 / 踩过什么坑**：兼容门禁、渲染前置、市场热挂载、pnpm 供应链行为。
- **换版本怎么办**：§5.1 卸载、§5.2 升级（同样不写版本）、§5.3 换宿主后要重做的 5 项、§5.4 门禁豁免。

**基准环境**：DSH `0.2.2-rc.5`（桌面版宿主，本机只剩这一套 profile；旧 `0.2.0-rc.2` 已于 2026-10-29 删除）｜ Windows 11（22631）｜ PowerShell 7.7.0 ｜ `DSH_HOME=%USERPROFILE%\.dsh` ｜ profile `…\profiles\desktop`。

**原文开篇的四条硬规则**（记不住细节时只记这四条）：

| # | 规则 | 原文位置 |
|---|---|---|
| 1 | 装得上 ≠ 挂得上。`add` 成功只代表下载/链接成功；声明不满足宿主的插件在启动时被**静默拒绝挂载**（进程不报错，`--dump-config` 里 grep 不到挂载 id）。装完必须按 §4.1 验证 | §4.1、附录 B.2 |
| 2 | 第 9 条 `dsh-univer-office` 有**强制前置**：必须先放一个真 Chrome/Chromium 到它自己的缓存目录（或用 `UNIVER_RENDER_BROWSER` 指过去），漏做则截图/打印 PDF 全失败 | §2.5、附录 A |
| 3 | 用**插件市场**装的插件，装完先重启一次宿主再看设置页（市场用 `mkt-` 前缀临时 id 热挂载，带设置页的插件会报「…设置区尚未注册」） | §3.3、附录 B.3 |
| 4 | 清单**不锁版本**：命令里只写包名，装时取与当时运行版本相匹配的最新版；出现不兼容告警时优先换到能过门禁的**较新**版本 | §1.1、§5.2、§5.4 |

## 2. 现状

### 2.1 目录本体

本目录共三件：本文导读、[`插件配置/`](插件配置/README.md)（安装原文 ＋ 7 件设置快照实体文件 ＋ 该目录自己的 README）、`_脚本/`（3 个只读小工具：`asar-cat.mjs`／`asar-list.mjs`／`npm-times.mjs`）。原 `univer演示/`（Univer 四个 Unit 演示的 md／SVG 源、12 个 `univer_*` 调用脚本、截图与导出件）已于 **2026-12-03** 按作者指令删除（进回收站，可从 Git 历史或提交 `c25d31e` 取回）。子目录 `插件测试\` 已于 2026-10-28 按作者指令删除（异机快照，进回收站）。**本目录自 2026-11-16 起是 Git 仓**（所有者手动建，分支 `main`，基线提交 `6da95a4`）：回退＝`git checkout`／翻 commit；裸仓镜像在 `../DR/git-dr/02-DSH插件清单.git`；`univer演示/*.univer`（5.3 MB 派生物）当年就不入库。2026-11-16 之前的各轮改前件仍在 `../DR/workspace-dr/02-DSH插件清单/`（登记于 `../DR/workspace-dr/MANIFEST-2026.md`；旧的 `../backfile/` 已整批移入 `../DR/history/` 只读）。

原文成长史只记口径变化，不记行数：2026-10-02 落笔 → 10-12 自足版重写（删掉写死版本的命令）→ 10-16 收窄到「本机实装」→ 10-28 补第 19 条 → 11-02 补第 20 条并把设置快照拆成目录 → 11-16 第 16 条换成 `dsh-deadline-guard`、按新宿主重抄快照 → **12-03 第 16 条换 `dsh-boot-suite`、第 19 条换 `@copylee/dsh-computer-use`、补第 21 条 `dsh-purge-community`**，按 0.2.2-rc.5 重抄快照。细节见 §3.1 与 `../log/`。

### 2.2 单 profile 现状（2026-12-03 复核）

- **只剩一套 profile**：`%USERPROFILE%\.dsh\profiles\desktop`（宿主 `0.2.2-rc.5`，**21 deps／28 bundles ＝ 7 官方 ＋ 21 插件**；`dsh-experimental-agent-team-profile` 已不在列）。旧普通 profile 已删，原文与导读**不再做「普通 vs 桌面」两套并列**，只在 §2.1 保留差异表（新机器上可能用 CLI 宿主）。
- **配置条数**：`cordis.patch.yml` **29 条顶层 entry**（＝**28 个有效 id**，`univer` 多一条重复覆盖 ⇒ 29 条有效 entry；**无失效行**：13 个旧 id／15 条失效 entry 于 2026-11-16 清理，`mcp-dsh-computer-use-win` 于 2026-12-03 清理）、`dependencies` **21**、bundles **28**、挂载 id **37 个（35 启用／2 停用）**。**`cordis.yml` 是空壳**：生效树由 bundles ＋ patch 合成，**别拿它数 id**。
- **设置快照与口径**：patch 里**没有密钥**（`models`／`providers` 皆空）；`agent-default-model.reasoningEffort` 为 **`high`**；`mnemon.embedding.protocol: openai`（端点 `http://localhost:11434`、模型 `nomic-embed-text`）。实体快照在 [`插件配置/`](插件配置/README.md)。
- **dump 口径**：桌面版**不能**直接 `--dump-config`（`profile desktop is managed exclusively by the Electron application`），要用「孪生 profile ＋ junction」办法（原文 §4.1）。
- **插件集合演变**：10-09 新装 → 10-14/15 新增 4 条 → 10-16 第 18 条 → 10-28 第 19 条 → 11-02 第 20 条 `dsh-unlag` → **11-16 第 16 条 `dsh-task-progress` → `dsh-deadline-guard`**（条数仍 20）→ **12-03 第 16 条 → `dsh-boot-suite`、第 19 条 `dsh-computer-use-win` → `@copylee/dsh-computer-use`、补第 21 条 `dsh-purge-community`**（21 条）。
- **`billion-context` 版本（2026-12-03 复核）**：`node_modules/.pnpm/lock.yaml` 与 profile `pnpm-lock.yaml` 都对齐 **0.1.218**，`dsh plugin list` 报 0.1.218；`pnpm-workspace.yaml` 的 `minimumReleaseAgeExclude` 21 行（每包一条）。
- **宿主侧残迹**：`D:\software\DSH\DSHdesktop\resources\app.asar.purge-handoff.json` 为 `phase: "failed"`（2026-11-27，`dsh-purge` 的 asar 补丁没落地），`runtime\cli\bin\dsh.cmd` 也被它改写成入口包装（665 B）。**三件标记与包装已于 2026-12-03 清理**（作者批准）：`dsh.cmd` 用原件 `dsh.cmd.dsh-purge.bak` 还原回 243 B（`dsh.cmd --version` = `0.2.2-rc.5`），四件一并进回收站（`$I0JPQRL.json`／`$IGF4JEF.log`／`$IICWL6E.rename-pending`／`$IZHRV86.bak`）；包装版留档 `DR/workspace-dr/02-DSH插件清单/dsh-cmd-2026-12-03-还原前-purge包装.cmd`，`app.asar` 自始至终未被改动。

### 2.3 已核实的遗留问题（2026-10-16 全部结案，无待确认）

- `DEEPSEEK_API_KEY` 仍有效（`GET /models` 200、余额 ¥108.76）；**key 从未落入本目录任何文件、输出或日志**，只有 shell 变量取用。凭据文件本身从不入库。
- 两份 `.plugin-manager\logs\operation-*\pnpm.log` 共 161 条，**没有一条以失败结束**；唯一含 `error` 字样的是 npm 下载重试警告，同一轮后续已装上。
- `billion-context` 0.1.179 → 0.1.184 是作者让另一次会话主动升级的，不是 pnpm 顺带刷新，**结案**。

### 2.4 历史

本目录曾与工作区根那份**旧总索引**（已过期的体积数）比对差异；该根索引已于 2026-10-05 整体删除（入回收站），那一条**已失去对象**，史料见 `../log/2026-10/10-05.md`。

## 3. 目录里有什么

| 文件 / 目录 | 说明 |
|---|---|
| [`插件配置/DSH-插件安装清单.md`](插件配置/DSH-插件安装清单.md) | **唯一的原始资料，也是唯一权威**。一份**自足可执行**的安装清单：只拿它一个文件，就能在新设备或新会话里装完 **21 个插件**并自验；**不写任何版本号**。结构 ＝ 头部（是什么／四步用法／版本策略／两条坑）＋ §1 装什么 ＋ §2 前置 ＋ §3 怎么装 ＋ §4 怎么验 ＋ §5 维护 ＋ 附录 A（配置与前置）／B（参考材料）／C（设置快照摘要 ＋ 指向 `插件配置/`）／D（本机实装台账） |
| [`插件配置/`](插件配置/README.md) | **可整体转发／搬移的单包**：安装原文 ＋ `cordis.patch.yml`（全量 29 条）＋ `cordis.patch.plugins-only.yml`（只含插件相关的 14 条／13 个 id，**推荐**）＋ 4 个插件配置文件（`status-rotator`／`billion-context`／`cost-meter`／`whale-widget`）＋ 该目录 README。用途见 §3.2 |
| `README.md` | 本文件：导读与索引（章节目录、命令要点、按场景的阅读顺序）。**只做导航，不复制原文的权威数据** |

原文引用的所有路径都在本目录**之外**（`%DSH_HOME%\profiles\desktop\`、`%USERPROFILE%\.cache\univer-cli-sdk\` 等）。

### 3.1 原文历代口径（按轮次，最新在前）

- **2026-12-03（第十三轮）按现状更新**：宿主升 **0.2.2-rc.5**；第 16 条 `dsh-deadline-guard` → **`dsh-boot-suite`**（开机动画；前者已卸载）、第 19 条 `dsh-computer-use-win` → **`@copylee/dsh-computer-use`**（自带 Node＋PowerShell 后端、光晕/圈画/示范）、补第 21 条 **`dsh-purge-community`**（GitHub Release tarball，npm 只有 0.0.0-stage 占位）⇒ 清单仍 21 条；挂载 id **32 → 37**（35 启用／2 停用）、bundles **27 → 28**；§1.1／§1.2／§2.2／§3.2／§4.1／§4.2／附录 A／B.4／C（重抄 29 条／8,032 B／332 行，plugins-only 14 条）／D 全同步；同日删掉 `univer演示/`（回收站）。
- **2026-11-16 建仓**：所有者把本目录做成 Git 仓（分支 2026-11-16 当日晚些时候由 `master` 统一改名为 `main`，提交号不变；提交身份 `xuan`／`xuanbaochen796@gmail.com`）。基线提交 `6da95a4` 收 42 个文件；`univer演示/*.univer`（5.3 MB，可由 `univer演示/脚本/` ＋ `svg/` 重建）与缓存类文件写进 `.gitignore` 不入库，截图／导出件作为证据入库。裸仓镜像 `../DR/git-dr/02-DSH插件清单.git`（`git fsck --full` 通过；克隆后 `README.md` 与 `插件配置/cordis.patch.yml` 的 sha256 与原件一致）；`../repos.lock`／根 `README.md`／`../AGENTS.md`／`../DR/` 同步登记。
- **2026-11-16（第十二轮）按现状更新**：宿主升 **0.2.2-rc.3**；第 16 条 `dsh-task-progress` → **`dsh-deadline-guard`**（GitHub 源码包）；`dsh-ops` 0.5.4 把 8 个 id 收成单行 `dsh-ops`；mnemon 11 个 id；`billion-context` 计 `bili-native`＋`bili-compaction-gate`；`dsh-unlag` 计 `dsh-unlag`＋`hmr` ⇒ 挂载 id **26 → 32**（30 启用／2 停用）；bundles **28 → 27**（官方自带 8 → 7）。§1／§2／§3.2／§4／附录 A／C（清理后重抄 28 条）／D 全同步。同日按作者批准清理 profile 现场：删 13 个失效 id／15 条失效 entry、回收 `compatibility.json`、`billion-context` 对齐 0.1.215。
- **2026-11-02（第十一轮）原文搬进 `插件配置/`**（作者：一个文件夹方便转发或移动）：`插件配置/` 从此＝可整体转发的单包；原文 12 处相对链接改成同目录形式，本导读与根 README 同步。
- **2026-11-02（第十轮）更新整理 ＋ 设置快照拆包**：补第 20 条 `dsh-unlag`（桌面端刷新按钮，挂载 id `dsh-unlag`）；第 14 条 `dsh-ops` 改写为 0.4.4 口径（6 个 id 默认启用、3 个默认停用）；附录 C 拆出成 `插件配置/`。
- **2026-10-28（第九轮）按现状更新整理**：补第 19 条 `dsh-computer-use-win`（经官方 `@deepseek-ai/dsh-mcp-client` 桥挂载包内 `mcp\server.mjs`，工具名 `mcp__wincu__*`，**必须跑在桌面版 Electron 宿主**）；`dsh-context` 挂载 id 确认；`cordis.yml` 已变空壳；删子目录 `插件测试\`。
- **2026-10-16（第八轮）§1.1 收窄到「本机实装」**（作者：我只要我安装的插件，让新电脑的 DSH 读完就能自行安装）：主表由「两套 profile 并集」收窄为桌面版实装的 18 条，三个仅旧 profile 装过的包移出主表。
- **2026-10-16（第六／七轮）**：第六轮按磁盘清点并集 21 个包、补第 19 条 `dsh-task-progress`、新增「附录 D 实装台账」；第七轮把 `genui`／`skills-manager` 由「清单外可选件」并入主表，**目录状态改「维护中」**。
- **2026-10-15（第五轮）**：§1.1 增 4 条（`dsh-mnemon`／`dsh-btw`／`dsh-ops`／`dsh-rewind-plugin`），附录 C 按当天磁盘重抄。
- **2026-10-12（第二～四轮）**：第二／三轮把原文改成「只拿这一个文件就能装完并自验」的自足版 —— 删掉所有写死版本的命令与逐版本登记表，章节重排为 §1 装什么 → §2 前置 → §3 怎么装 → §4 怎么验 → §5 维护，参考材料下沉附录 B；第四轮加附录 C（插件设置快照）。
- **2026-10-10（双宿主重构）**：基准一度改为普通 profile ＋ 桌面版并列，第三轮起全部取消。
- **改前快照**：2026-11-16 建仓前的改前件在 `../DR/workspace-dr/02-DSH插件清单/`（`<原名>-<日期>-<事项>.*`，登记于 `../DR/workspace-dr/MANIFEST-2026.md`）；更早各轮在 `../DR/history/`（原 `backfile/`，只读）。2026-11-16 建仓之后以 commit 为回退点（`git log`／`git checkout <commit>`），改前件不再复制。逐字节可回退；旧版 §0–§8 全文只在这些快照、commit 历史与 `../log/` 里可查。

### 3.2 `插件配置/` 目录（装完插件后搬设置用）

2026-11-02 新建，同日晚些时候安装原文也搬了进来 —— 所以它**单拿出去就能装插件 ＋ 搬设置**（原文附录 C 只是它的摘要与入口）。目标：**一台没装插件的新机器，读完整个 `02-DSH插件清单/` 就能装完并配好。**

- **三条路线**（详见目录内 README）：**A** 宿主版本相同 → 整份 `cordis.patch.yml`（29 条）合并进新 profile 的 patch；**B（推荐）** 宿主版本不同／只想带插件 → `cordis.patch.plugins-only.yml`（14 条／13 个 id）追加到顶层数组；**C** 只要 4 个插件配置文件 → 按表放到 `%DSH_HOME%\…` 或 `~\.config\…`。
- **不需要抄的**：`%DSH_HOME%\.credentials.yaml`（凭据）、`rewind-snapshots\`、`.mnemon\` 记忆库、`sessions\`、成本账本整份。
- **校验**：搬完**重启宿主** → 设置页逐项看一眼 → 用原文 §4.1 核挂载 id（**id 都在但设置没生效 ⇒ patch 没合并成功，或没重启**）。

## 4. 怎么用 / 关键约定

### 4.1 清单原件的章节索引（章节名 ＋ 该节讲什么 ＋ 什么时候读）

**本表不记绝对行号**：原文每次重写都会整体位移，行号天生会漂。定位方式＝按下面的**章节名**在原文里搜（标题一律带 `## N.` / `### N.M` 编号，搜编号即可跳转）。

| 章节 | 这一节讲什么 | 什么时候读 |
|---|---|---|
| 头部 | 这份文件是什么、**四步用法**、**版本策略**、平台前提、**两条最容易踩的坑**、`<P>` 占位符提醒 | 先读，建立全貌 |
| **§1 装什么（21 个插件）** | 安装顺序（彼此独立、顺序无关；第 9 条最重且额外要 Chrome，建议放最后）＋ 1.1 二十一条表 ＋ 1.2 不要装的三类 | 判断「装哪些」 |
| ├ 1.1 二十一条清单 | 每条＝**安装标识**｜**挂载 id**（验证用，**常与包名不同**：`dshmarket`→`dsh-market`、`billion-context`→`bili-native`、`@michengai/dsh-archive-manager`→`ui-workspace-archive-manager` …）｜用途一句话｜来源。**全表没有版本列** | 装之前 |
| ├ 1.1 第 16 条 | `dsh-boot-suite`：两幕开机动画（暖白／鲸鱼娘扫描睁眼）、导入视频/图片、聊天背景、iframe 启动模板；**更新前自动回滚**；只在桌面 App 窗口显示 | 想要开机观感／换背景 |
| ├ 1.1 第 19 条 | `@copylee/dsh-computer-use`：Windows 电脑操作（看屏幕／点鼠标／敲键盘／圈画示范／划禁区），工具面 `computer`／`computer_batch`／`windows`／`ui_elements`／`show_user`；每个 App 先 `request_access` 授权 | 想知道要不要装／为什么无效 |
| ├ 1.1 第 21 条 | `dsh-purge-community`：提示词／规则清洗与回滚、状态自检、演练台与 `unrestricted` 预设；会给宿主 `app.asar`／`dsh.cmd` 动手（本机 asar 补丁 handoff 失败、CLI 入口曾被改写，2026-12-03 已还原），**宿主升级后要重跑安装** | 想知道代价 |
| ├ 1.1 第 20 条 | `dsh-unlag`：桌面端**刷新按钮** —— 改插件不用重启、卡了手动刷一下、可让 Agent 自助刷新；包内 patch 同时打开宿主 `hmr` entry；**只在桌面 App 窗口出现**；日志 `%DSH_HOME%\unlag-reload.log` | 同上 |
| └ 1.2 不要装的三类 | ① DSH 自带 bundle 不要 `add`（本机 7 个）；② 试装后淘汰的 4 个（理由见附录 B.4）；③ 只认「21 个插件 ＋ 37 个挂载 id」 | 核对数量／避免装重复 |
| **§2 前置条件（缺一不可）** | 五道门槛 ＋ 桌面版与普通 profile 的差异 | **动手前必读** |
| ├ 2.1 平台与宿主 | Windows + PowerShell；两种宿主差异表；`--profile` 必须写在**子命令之后**；桌面版不能直接 dump；`[EPERM] … rename pnpm-lock.yaml.<数字>` 原样重跑 | 第一件事 |
| ├ 2.2 定位 profile 与 CLI | `$env:DSH_HOME`／列 `profiles\`／`dsh --version`／桌面版用 `-Filter dsh.cmd` 定位；⚠️ **必须用「与宿主同版本」的 CLI**，否则出现假告警 | 装之前 |
| ├ 2.3 Node 与 pnpm | 只说「宿主能跑起来就说明已就位」＋ 自查命令，不写死版本号 | 新机器/新宿主 |
| ├ 2.4 网络与镜像 | 换 npm 源（单次 `--registry=`／写进 `pnpm-workspace.yaml`）；第 1 条若走 GitHub 源码要能连 `codeload.github.com` | 国内网络／第 1 条装不上 |
| └ 2.5 第 9 条的 Chrome 前置 | ⚠️ 最值得单独读：症状 `UNIVER_RENDER_RENDER_FAILED … Code: 0`、根因（只在自己缓存目录找 Chrome，空则回退 Edge 而 Edge 在此上下文 exit 0）、**两条修法**（`@puppeteer/browsers` 下到 `%USERPROFILE%\.cache\univer-cli-sdk\browsers`；或 `UNIVER_RENDER_BROWSER` 指到已有 Chrome）、验证方式、`range` 不能带表名的坑、孤儿进程清理 | 装第 9 条时**必读** |
| **§3 怎么装** | 备份 → 一段循环装完 → 装完必做 | **主流程** |
| ├ 3.1 先备份 ＋ 记录基线 | 整目录备份；**只想留回退能力就备 4 个文件**（`package.json`／`pnpm-lock.yaml`／`pnpm-workspace.yaml`／`cordis.patch.yml`）；装前 `list` ＋ `--dump-config > before` | 动手第一步 |
| ├ 3.2 一次装完（只写包名） | `$pkgs` 只放包名 ＋ `foreach` 循环；「取最新」的口径与 `@latest`／`minimumReleaseAgeExclude`；带 `@scope/` 加引号；**`add` 一条会顺带重算整棵依赖**；`ERR_PNPM_GIT_DEP_PREPARE_NOT_ALLOWED` → `allowBuilds` | **核心操作** |
| └ 3.3 装完必做 | **重启宿主**（含市场热挂载的 `mkt-` 临时 id）；跑一次 Chrome 前置与截图/打印 PDF；设置页保存的值＝写进 `cordis.patch.yml`（改完要重启，别在旧值上点保存） | 装完立刻做 |
| **§4 怎么验（必做）** | 门禁会静默拒挂，**验收只看挂载 id** | **装完必做** |
| ├ 4.1 三条命令 | `list`（期望末尾 `21 packages`、无 `incompatible with`）＋ `--dump-config` ＋ 核对 **37 个 `- id:` 行**；**不要用宽匹配**（`id: univer` 会命中 `/univer-viewer/…`）；桌面版走「孪生 profile ＋ junction」 | **验收主命令** |
| ├ 4.2 自检清单 | 逐项打勾：包数／`node_modules` 目录／37 个 id／`bundles` 内容（28 条）／重启／Chrome 与两个渲染工具各跑一次／新会话能看到新工具／设置页条目／两个实时预览开关 | 逐项打勾 |
| └ 4.3 常见失败与处置 | 三条已知**无害**告警（`patch: entry "…" not found`，判定一律以 `- id:` 为准）／设置区「尚未注册」／`Code: 0`／`EPERM … rename`／`ERR_PNPM_GIT_DEP_PREPARE_NOT_ALLOWED`／装了却用不上 | 出任何意外时 |
| **§5 维护** | 卸载／升级／换宿主／门禁豁免 | 日常维护 |
| ├ 5.1 卸载 | `remove <包名>`；**不会**清插件自己的数据目录与空壳 scope；卸载后要重启 | 卸载时 |
| ├ 5.2 升级（同样不写版本） | `add <包名>@latest`；升级前先备份；改了宿主端代码的要重启；回退＝装更旧版本或恢复备份 | 升级时 |
| ├ 5.3 换 DSH 版本后要重做的 5 件事 | 重跑 §4.1／逐个确认设置页／确认 Chrome／确认状态文案与市场入口／peer 兼容以实测为准 | 换版本时 |
| └ 5.4 硬要用被门禁拦下的插件 | `allow-version`／`version-exemptions`／`revoke-version`；**逐精确版本**生效、风险自负 | 强上时 |
| **附录 A 各插件配置与前置细节** | 21 行表（＝§1.1）＋ 尾部 3 行（旧普通 profile 专有，该 profile 已删）：配置位置／状态文件／环境变量／已知副作用 | 装完配置／排障 |
| **附录 B 参考材料** | B.1 版本策略与「怎么查当时最新版本」（`npm view <包名> version`）／B.2 兼容门禁原理／B.3 市场热挂载原理／B.4 已淘汰与已选定 | 想知道「为什么」 |
| **附录 C 设置快照（摘要 ＋ 指向 `插件配置/`）** | 实体文件已外置（见 §3.2）；本节留 C.1 摘要（哪 14 条与插件相关、顺序不影响生效、`reasoningEffort: high`、2026-12-03 重抄后无失效行）／C.2 四文件与原件路径表／C.3 界面手动项；两条 ⚠️（**凭据不进本工作区**、字段缺失即忽略） | 想连设置一起搬机器时 |
| **附录 D 本机实装台账** | 2026-12-03 单 profile 快照：装了哪些包、实装版本、挂载 id、启用状态、对应 §1.1 第几条（**21 个包一条不多一条不少**；37 个 id＝35 启用＋2 默认停用）＋ profile 级文件实测 ＋ 宿主侧残迹 ＋ 已有更新但未装的新版清单 ＋ 复核办法 | 对照本机实装／换机器前 |

### 4.2 常用命令要点（原文散落各处，此处汇总；**变量必须先替换**）

核心约定：**`<P>` / `$P` 就是你的 profile 名，不要照抄示例**；**命令里一律不写版本号**。

```powershell
# 1) 备份 + 基线（§3.1）——最低限度备这 4 个文件
$P = '<你的 profile 名>'
$prof = Join-Path "$env:DSH_HOME\profiles" $P
dsh plugin --profile $P list
dsh --profile $P --dump-config > dump-config-before.yml

# 2) 安装（§3.2）——**只写包名，不写版本**
$R = '--registry=https://registry.npmmirror.com/'     # 不需要可去掉
$pkgs = @(
          'dsh-whale-widget','dshmarket','dsh-better-sidebar','dsh-context',
          'dsh-prompt-enhance','billion-context','@michengai/dsh-archive-manager','dsh-free-search',
          'dsh-univer-office','dsh-status-rotator','dsh-cost-meter','dsh-mnemon',
          '@michengai/dsh-btw','dsh-ops','dsh-rewind-plugin',
          'dsh-boot-suite',
          '@changfenhuang/dsh-genui','@michengai/dsh-skills-manager','@copylee/dsh-computer-use',
          'dsh-unlag',
          'dsh-purge-community'   # 不在 npm：装不上时改用原文 §3.2 的 GitHub Release tarball 地址
        )
foreach ($p in $pkgs) { dsh plugin --profile $P add $p $R }

# 3) 验证（§4.1）——门禁会静默拒挂，这步不能省
dsh plugin --profile $P list                          # 期望末尾 21 packages，且无 incompatible with
dsh --profile $P --dump-config > dump-config-after.yml   # 桌面版不能直接 dump（走 §4.1 孪生 profile）
$ids = @(
         'dsh-whale-widget','dsh-market','better-sidebar','dsh-context','prompt-enhance',
         'bili-native','bili-compaction-gate','ui-workspace-archive-manager','web-search-free',
         'univer','status-rotator','cost-meter','genui','skills-manager','michengai-btw',
         'dsh-ops','dsh-rewind-plugin','dsh-boot-suite','copylee-computer-use',
         'dsh-unlag','hmr',
         'dsh-purge','dsh-purge-redteam','dsh-purge-presets','dsh-purge-redteam-store','dsh-purge-redteam-ui',
         'mnemon-bundle','mnemon','mnemon-source-runtime','mnemon-source-documents',
         'mnemon-source-memory-spaces','mnemon-source-skills','mnemon-strategy-default-three-tier',
         'mnemon-strategy-general','mnemon-strategy-auto-capture','mnemon-strategy-light-context',
         'mnemon-strategy-scoped'
       )
$ids | ForEach-Object { '{0,-34} {1}' -f $_, (Select-String -Path dump-config-after.yml -Pattern "^\\s*- id: $_\\s*$").Count }   # 每行都应是 1

# 4) 卸载 / 升级（§5.1 / §5.2）
dsh plugin --profile $P remove dshmarket
dsh plugin --profile $P add <包名>@latest              # 升级：同样不写死版本
```

兼容门禁豁免用 §5.4 的 `allow-version` / `version-exemptions` / `revoke-version`（**逐精确版本**生效，风险自负）。

**只有第 9 条需要额外一步（§2.5，漏做则截图/打印 PDF 全废）**：

```powershell
$env:PUPPETEER_DOWNLOAD_BASE_URL='https://cdn.npmmirror.com/binaries/chrome-for-testing'
npx @puppeteer/browsers install chrome@<插件期望的 buildId> --path "$env:USERPROFILE\.cache\univer-cli-sdk\browsers"
# buildId 不确定（本文不预先写死）就用方案 B，直接指到已装的 Chrome：
$env:UNIVER_RENDER_BROWSER = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
```

**卸载/装完之后的「生效」口诀**：命令行装 → 多数只要 **F5 刷新浏览器**；例外三种 —— `dsh-status-rotator` **首次**要重启一次 `dsh web`、**市场装的**（带设置页）要重启一次、改插件宿主端 `lib/` 要重启。**桌面版另有一条**：手改它的 `cordis.patch.yml` 后要**重启整个桌面版应用**。

### 4.3 要装新插件时，按什么顺序读（三档）

| 场景 | 阅读顺序 | 理由 |
|---|---|---|
| **在一台新机器上整套复现** | 原文头部 → **§1** 装什么 → **§2** 全部（先判清在哪种宿主上）→ **§3.1** 备份 → **§3.2** 循环 → **§2.5**（第 9 条 Chrome）→ **§3.3** 装完必做 → **§4** 验证与自检 → [`插件配置/`](插件配置/README.md)（想连设置一起搬时） | 原文声明的路径就是「从上到下做即可复现」 |
| **只加装一个新插件**（宿主版本不变） | ① **§1.1** 看有没有现成条目 → ② **附录 A** 判断要不要配什么 → ③ **§3.1** 备份那 4 个文件 → ④ **§3.2** 追加一条**不带版本**的包名 → ⑤ **§4.1** 验证 id 多了一个 → ⑥ 市场装且带设置页的读 **§3.3** → ⑦ 照 **附录 A** 补配置 | 短路掉无关历史章节 |
| **升级宿主 / 换 DSH 版本** | ① **§4.1** 重跑验证（门禁判定会变）→ ② **§3.1** 备份 → ③ **§5.3** 换宿主后要重做的 5 项 → ④ 附录 B.2 → ⑤ **§5.4** 强上豁免 → ⑥ 必要时照 **§5.2** 升插件 | 换版本时唯一真正的风险面就是兼容门禁 |

**三个最容易踩的雷**：① `add` 成功 ≠ 挂上了，必须按 **§4.1** 用 `--dump-config` 核对挂载 id；② 装不上／装到旧版多半是**门禁或最小发布龄策略**，不要盲目写死版本；③ **要重启的场景别省** —— 市场装的带设置页插件报「设置区尚未注册」＝没重启。

## 5. 与其它目录的关系

| 关系 | 说明 |
|---|---|
| `01-小说/` 下的两个项目 | **无关**。那边是小说写作与排版交付，本目录不参与其任何生产或交付 |
| [`scripts/排版与校验/`](../scripts/排版与校验/README.md) | **无关但互补**：那边是 `md→docx` 排版工具链与手册；本目录不引用它的任何脚本 |
| 工作区根 [README.md](../README.md) | **总入口（索引型）**，本目录在其中有一行；本 README 是那一行的展开版 |
| DSH 本体（本机 agent harness） | **本项目记录的就是 DSH 自身**：插件清单、profile 目录、兼容门禁、插件市场。是**环境运维记录**，不是业务资产 |

## 6. 变更记录

本文件不记流水：所有变更记在 `../log/<年-月>/<月-日>.md`（一天一件、只追加）；写法约定与月度索引见 `../log/README.md`。
最近一轮：**2026-12-03 按插件现状刷新**（宿主 0.2.2-rc.3 → **0.2.2-rc.5**；第 16 条 `dsh-deadline-guard` → `dsh-boot-suite`、第 19 条 `dsh-computer-use-win` → `@copylee/dsh-computer-use`、补第 21 条 `dsh-purge-community`；挂载 id 32 → 37；bundles 27 → 28；patch 29 条、plugins-only 14 条；同日按作者指令删 `univer演示/`）。上一轮：**2026-11-16 按插件现状刷新**（宿主 0.2.2-rc.3；第 16 条换 `dsh-deadline-guard`；挂载 id 26 → 32；bundles 28 → 27；patch 28 条（清理后）、plugins-only 13 条；`reasoningEffort` low → high；备份改到 `DR/workspace-dr/`；同日由所有者建 Git 仓，基线提交 `6da95a4`）。上一轮：2026-11-14 按骨架整理（补 `入口` 字段、压缩抬头与 §2／§3.1 的巨型段落、删掉与「数字口径」矛盾的件数/字节/sha 登记、章节目录改短锚点；未改任何插件事实）。再上：2026-11-02（原文刷新到 20 个插件／26 个挂载 id；设置快照拆到 `插件配置/`，同日原文也搬进去成为可整体转发的单包；全篇改单 profile 口径）。
