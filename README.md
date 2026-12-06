<div align="center">

# DSH 插件清单

**20 个实测在用的 DSH 第三方插件 ＋ 1 个可选件 —— 清单、安装脚本、验收脚本与设置快照**

![baseline](https://img.shields.io/badge/baseline-DSH%200.2.2--rc.5-blue?style=flat-square)
![platform](https://img.shields.io/badge/platform-Windows%2010%2F11-0078D4?style=flat-square)
![shell](https://img.shields.io/badge/shell-PowerShell%207-5391FE?style=flat-square)
![packages](https://img.shields.io/badge/packages-20-2ea44f?style=flat-square)
![mount ids](https://img.shields.io/badge/mount%20ids-32-2ea44f?style=flat-square)
![optional](https://img.shields.io/badge/optional-1-orange?style=flat-square)

[快速开始](#快速开始) · [插件总表](#插件总表) · [可选件](#可选件默认不装) · [目录结构](#目录结构) · [设置快照](#设置快照) · [获取帮助](#获取帮助) · [给 LLM 与 Agent 的部分](#第二部分给llm与agent看) · [故障排查](docs/troubleshooting.md)

</div>

> 本文件分两部分：**上半给人看**（这是什么、怎么装、装了什么、怎么验）；**下半给 LLM／Agent 看**（文件地图、不变量、命令、改动规则、失败语义）。只想知道怎么装，看上半就够。

---

## 第一部分：给人看

### 这是什么

一台 Windows 11 机器上实测在用的 DSH（DeepSeek Harness）第三方插件集合，做成**照着跑就能装、装完能自验**的三件套，外加一份可选的设置快照。

基线：DSH 桌面版 `0.2.2-rc.5`、Windows 11 22631、PowerShell 7.7.0、单 profile（`desktop`），2026-12-03 实测、2026-12-06 重定口径——**核心 20 个包 / 32 个挂载 id（30 启用 + 2 停用）**，另有 **1 个可选件**（`dsh-purge-community`，默认不装，见[可选件](#可选件默认不装)）。

### 它解决什么问题

DSH 的第三方插件是散的：包散在 npm 与 GitHub，装法各不相同，版本又和宿主强耦合。想复刻一台机器的插件环境，通常要翻几十个上游 README，把同样的坑踩一遍。

这个仓把「一台机器上真实在跑的东西」固化成三件事：

- **一份台账**：20 个包、32 个挂载 id、上游地址、用途、坑点，全落在一个 JSON 里；
- **一套脚本**：装（先做回退点）、验（认挂载 id 不认返回码）、查依赖（含断网兜底）；
- **一份快照**：插件设置与 `cordis.patch.yml` 的纯文本副本，不含凭据。

**适用**：Windows 上用 DSH 桌面版、想一次装齐或迁移到新机器的人。**不适用**：其他平台、其他宿主版本——先看 [`docs/compat.md`](docs/compat.md) 的版本矩阵。

### 为什么不是一份 `package.json`

三个真实约束决定了这里的结构：

1. **`add` 一条会重算整棵依赖**，可能顺带升级别的插件 → 安装前必须先做回退点。
2. **装得上 ≠ 挂得上**：新版宿主有兼容门禁，`add` 成功仍可能在启动时被**静默拒挂** → 必须有独立的验收步骤，认挂载 id 不认返回码。
3. **不锁版本**：插件与宿主版本强耦合，锁死反而装不上 → 安装命令只写包名，装时取与当前宿主匹配的最新版。

### 快速开始

**0. 查环境**（有 PowerShell 7、Python 3.10+、pypdf 就跳过；缺的用 `setup-toolchain.ps1` 装，断网机器用 `fetch-offline.ps1` 预下载）

```powershell
cd toolchain
pwsh -NoProfile -File .\check-toolchain.ps1        # 末行 RESULT: OK 即齐
```

**1. 装核心 20 个**

```powershell
cd ..\plugin-manifest
pwsh -NoProfile -File .\install.ps1 -Profile desktop `
  -DshCli 'C:\Program Files\DSH\resources\runtime\cli\bin\dsh.cmd'
```

普通 `dsh web` profile 去掉 `-DshCli` 即可。国内镜像默认开（`-Registry ''` 关闭）。脚本会先把 5 个配置文件备份到 `.backup-desktop-<时间戳>`。

**2. 重启宿主**

桌面版退出整个应用再启动；普通 profile 重启 `dsh web`。第 10 条 `dsh-status-rotator` 首次装完**必须**重启一次。

**3. 验**

```powershell
pwsh -NoProfile -File .\verify.ps1 -Profile desktop -TwinProfile `
  -DshCli 'C:\Program Files\DSH\resources\runtime\cli\bin\dsh.cmd'
```

看到 `RESULT: OK` 才算装完。装了可选件再加 `-IncludeOptional`。

### 插件总表

| # | 安装标识 | 挂载 id | 用途 |
| --- | --- | --- | --- |
| 1 | `dsh-whale-widget` | `dsh-whale-widget` | 余额小鲸鱼挂件（余额／今日用量／峰谷定价／泡泡音效） |
| 2 | `dshmarket` | `dsh-market` | 插件市场 GUI |
| 3 | `dsh-better-sidebar` | `better-sidebar` | 侧边栏增强 |
| 4 | `dsh-context` | `dsh-context` | 上下文占用面板 ＋ `/context` |
| 5 | `dsh-prompt-enhance` | `prompt-enhance` | 提示词增强 |
| 6 | `billion-context` | `bili-native`、`bili-compaction-gate` | 上下文管理与压缩（会关闭宿主原生自动压缩） |
| 7 | `@michengai/dsh-archive-manager` | `ui-workspace-archive-manager` | 会话归档 |
| 8 | `dsh-free-search` | `web-search-free` | 免 API key 搜索 provider（接管宿主 `web` 节） |
| 9 | `dsh-univer-office` | `univer` | Office／Univer 读写、截图、打印 PDF（需真 Chrome；约 226 MB） |
| 10 | `dsh-status-rotator` | `status-rotator` | 状态栏文案轮换（首次装完要重启） |
| 11 | `dsh-cost-meter` | `cost-meter` | 成本统计面板与配额条 |
| 12 | `dsh-mnemon` | `mnemon-bundle` 等 11 条 | 分层记忆（运行时记忆／项目档案／记忆空间） |
| 13 | `@michengai/dsh-btw` | `michengai-btw` | 一次性只读旁问 `/btw` |
| 14 | `dsh-ops` | `dsh-ops` | Windows bash／PowerShell 7 ＋ Rust 高速读写检索工具面 |
| 15 | `dsh-rewind-plugin` | `dsh-rewind-plugin` | 同窗口对话回退（↶ `/rewind` `/undo`） |
| 16 | `dsh-boot-suite` | `dsh-boot-suite` | 开机动画与启动模板（桌面窗口） |
| 17 | `@changfenhuang/dsh-genui` | `genui` | 生成式 UI（`dsh-ui` 围栏：表格／图表／表单／mermaid／3D） |
| 18 | `@michengai/dsh-skills-manager` | `skills-manager` | 技能管理面板 |
| 19 | `@copylee/dsh-computer-use` | `copylee-computer-use` | 电脑操作工具面（`computer`／`windows`／`ui_elements` 等） |
| 20 | `dsh-unlag` | `dsh-unlag`、`hmr` | 桌面端刷新按钮 |

上游仓库、每个包的完整 id 列表与备注见 [`plugin-manifest/plugins.json`](plugin-manifest/plugins.json)；逐条说明见 [`docs/plugins.md`](docs/plugins.md)。

**不要装**宿主自带的 7 个 bundle（`@deepseek-ai/dsh-base`、`@deepseek-ai/dsh-web-app` 与 5 个 `@deepseek-ai/dsh-experimental-*`）——不是因为它们坏，是因为 npm 的 `latest` 标签停在上一代，命令行装会拉旧代核心包，要装就走插件管理器（实测与理由见 `docs/plugins.md` 末三节）；**已淘汰** 4 个（`dsh-ppt`、`dsh-office-tools`、`@zhtx2026/dsh-pdf`、`@vectorize-io/hindsight-coding-agents`）。

### 可选件：默认不装

`dsh-purge-community`（挂载 id：`dsh-purge`、`dsh-purge-redteam`、`dsh-purge-presets`、`dsh-purge-redteam-store`、`dsh-purge-redteam-ui`）——提示词／规则清洗与管理、演练台、unrestricted 预设。

它**不在核心 20 条里**，因为代价与核心插件不同：会改宿主指令层与宿主文件、不在 npm、宿主每次升级都要重装、卸载有残留。**装前先读风险与免责**：

- 文档：[`optional/purge/README.md`](optional/purge/README.md)（法律风险、安装风险、声明）
- 安装：`pwsh -NoProfile -File .\optional\purge\install.ps1 -Profile desktop -IAcceptRisk`（不带 `-IAcceptRisk` 只打印风险摘要并退出）
- 装完验收：`verify.ps1 ... -IncludeOptional`

### 目录结构

```text
02-DSH插件清单/
├─ README.md                       ← 本文件（仓库入口）
├─ 插件名单.md                      ← 20 个包名，一行一个
├─ plugin-manifest/                ← 事实层 + 执行层 + 验证层
│  ├─ plugins.json                 ← 台账：包 → 挂载 id → 用途 → 上游；optional[] 存可选件
│  ├─ install.ps1                  ← 逐条安装（只写包名，装前做回退点）
│  ├─ verify.ps1                   ← 逐 id 精确核对，打印 RESULT: OK
│  └─ README.md                    ← 两个脚本的参数、行为与通过标准
├─ optional/
│  └─ purge/                       ← 可选件 dsh-purge-community：README.md（风险与声明）＋ install.ps1
├─ toolchain/                      ← 依赖体检与补装（pwsh 7 / Python / pypdf）
│  ├─ check-toolchain.ps1          ← 只查不改，末行 RESULT: OK / FAIL
│  ├─ setup-toolchain.ps1          ← 联网补装（-Offline 用本地安装包）
│  ├─ fetch-offline.ps1            ← 在联网机器预下载安装包到 offline/
│  └─ offline/README.md            ← 离线包清单与校验；安装包本体不入库
├─ configs/                        ← 设置快照（纯文本，不含凭据）
│  ├─ README.md                    ← 三条搬迁路线与落点
│  ├─ cordis.patch.yml             ← profile 覆盖全量（29 条）
│  ├─ cordis.patch.plugins-only.yml← 只含插件条目（14 条，推荐）
│  ├─ status-rotator.config.json
│  ├─ cost-meter.config.json
│  ├─ whale-widget.json
│  └─ billion-context.config.json
└─ docs/
   ├─ plugins.md                   ← 插件逐条详解（20 条 + 可选件一节）
   ├─ plugin-configs.md            ← 各插件的配置位置、前置细节与三条参考原理
   └─ troubleshooting.md           ← 常见失败与处置
```

### 设置快照

`configs/` 装的是「插件设置」而不是插件本体，三条路线：

| 路线 | 内容 | 适用 |
| --- | --- | --- |
| A | 整份 `cordis.patch.yml`（29 条） | 宿主版本相同，要连界面／模型／权限一起复原 |
| B | `cordis.patch.plugins-only.yml`（14 条／13 个 id） | **推荐**：只碰插件条目 |
| C | 四个插件自有配置文件 | 最保守：只恢复那几个插件的偏好 |

落点与逐文件说明见 [`configs/README.md`](configs/README.md)。该目录**不含任何凭据**，`apiKey` 均为空串。

### 验收标准

`verify.ps1` 只在三条同时成立时打印 `RESULT: OK`（加 `-BootProbe` 则第四条也要成立）：

- 32 个挂载 id 在 `--dump-config` 里**各恰好 1 行**（`-IncludeOptional` 时再加可选件的 5 条）；
- `dsh plugin list` 全程无 `incompatible with`；
- `packages listed : 20`（`-IncludeOptional` 时 21）；
- 加 `-BootProbe` 时：真启动一次 profile，启动报告里 `did not activate` 为 0。

手动核对时**别用宽匹配**：`id: univer` 会把 `univer-viewer` 也算进去；整份 dump 的行数随宿主浮动，只认 id。

### 文档

| 文档 | 内容 |
| --- | --- |
| [`plugin-manifest/README.md`](plugin-manifest/README.md) | 两个脚本的参数、行为、`plugins.json` 字段、维护要点 |
| [`optional/purge/README.md`](optional/purge/README.md) | 可选件的法律风险、安装风险、声明与卸载 |
| [`toolchain/README.md`](toolchain/README.md) | 依赖体检／补装／离线包的用法 |
| [`configs/README.md`](configs/README.md) | 设置快照的六个文件、三条路线、落点、不要抄什么 |
| [`docs/plugin-configs.md`](docs/plugin-configs.md) | 各插件的配置位置与前置细节、门禁／热挂载／选型理由 |
| [`docs/plugins.md`](docs/plugins.md) | 20 个插件逐条 + 可选件：挂载 id、用途、上游、踩坑点 |
| [`docs/troubleshooting.md`](docs/troubleshooting.md) | 常见现象 → 原因 → 处置，含强制豁免与换宿主版本清单 |
| [`docs/compat-0.2.3-alpha.4.md`](docs/compat-0.2.3-alpha.4.md) | 0.2.3-alpha.4 实测：dsh-ops 门禁豁免、better-sidebar 失败、首屏授权动画（历史快照） |
| [`docs/compat.md`](docs/compat.md) | 版本兼容性审查：20 包 × 两代宿主的矩阵、engines／exports 两道门、升级 checklist（2026-12-06 两次实测带日期） |

### 基线

| 项 | 值 |
| --- | --- |
| 宿主 | DSH 桌面版 `0.2.2-rc.5` |
| 系统 | Windows 11 22631（x64） |
| Shell | PowerShell 7.7.0（`pwsh`） |
| profile | `desktop`（单 profile） |
| 实测 | 2026-12-03；核心 20 包／32 挂载 id（30 启用 + 2 停用）＋ 1 可选件 |

### 不含什么

为了可以公开分享，本仓刻意不含：`DSH_HOME` 绝对路径与用户名、任何 token／API key、代理地址、插件数据目录内容、会话记录、记忆数据库、安装包二进制（`toolchain/offline/*` 已 gitignore）。所有路径与版本以 `<P>`、`<版本>`、`<安装目录>` 表示。

### 获取帮助

装不上、验不过，先查 [`docs/troubleshooting.md`](docs/troubleshooting.md) 与 [`docs/compat.md`](docs/compat.md) 的版本矩阵；仍无解再提 Issue。提之前请附四样东西，缺一样基本无法定位：

1. `verify.ps1` 的完整输出（末行 `RESULT:` 与 exit code）；
2. `dsh --version` 与宿主安装方式（桌面版／`dsh web`）；
3. 出问题的包名，以及 `dsh plugin list` 里对应的那一行（有 `incompatible with` 就贴原文）；
4. 复现命令与结果（`docs/compat.md` §6 有模板）。

本仓是单人维护的个人实测记录：没有 CI，不承诺响应时间。

### 维护者

| 项 | 值 |
| --- | --- |
| 维护 | xuan（单人） |
| 更新触发 | 宿主升级、插件换代、踩到新坑 |
| 最近更新 | 2026-12-06（`v1.1.0`：`-BootProbe` 启动探针、版本兼容性审查） |
| 贡献 | 欢迎 Issue 与 PR；改清单前先读第二节 §4 的六步，否则 INV-1～INV-3 必破 |

### 声明

本仓只含清单、安装与验收脚本、设置快照，**不含任何插件代码**。各插件版权与许可归其上游作者，安装即从上游取包。可选件另有独立声明，见 [`optional/purge/README.md`](optional/purge/README.md)。基线数据来自单机实测，版本升级后请按 [`docs/troubleshooting.md`](docs/troubleshooting.md) 的清单重验。

许可证：[`LICENSE`](LICENSE) 为 MIT，覆盖本仓的清单、脚本与文档；它不改变任何插件的上游许可，也不覆盖 `optional/purge/` 那份独立声明。

---

## 第二部分：给LLM与Agent看

> 目标：任何 Agent 读完这几节就能**安全地改这个仓**——知道哪份文件是权威、改一处必须连带改哪几处、什么算改动成功、失败了看哪里。

### 0 权威顺序

1. `plugin-manifest/plugins.json` —— 唯一事实源（包 → 挂载 id → 用途 → 上游；`counts`；`optional[]`；`mountIds[]`；`bundledNotToAdd[]`；`retired[]`）。
2. `plugin-manifest/install.ps1`、`plugin-manifest/verify.ps1` —— 可执行事实；脚本行为与 JSON 冲突时以脚本实际行为为准，并判定 JSON 过期。
3. 其余 Markdown —— 派生物，只做解释；与 1、2 冲突时改文档，不改事实源。
4. 旧 `configs/DSH-插件安装清单.md`（2026-12-03 的 21 条自足版）已于 2026-12-06 删除：独有的配置细节并入 `docs/plugin-configs.md`，正文只在 Git 历史与工作区回收站里可查，**不作为现行清单**。

### 1 文件地图

| 路径 | 角色 | 改动代价 |
| --- | --- | --- |
| `plugin-manifest/plugins.json` | 事实层；`counts` 必须与数组长度自洽 | 高：任何增删都要连带改 4 处（见 §4） |
| `plugin-manifest/install.ps1` | 执行层；`$pkgs` 是**硬编码数组**，JSON 变了它必须手动同步 | 高 |
| `plugin-manifest/verify.ps1` | 验证层；读 JSON，逐 id 精确计数 | 中 |
| `plugins.json` 的 `optional[]` | 可选件台账；id 不得出现在 `mountIds[]` | 中 |
| `optional/purge/install.ps1` | 可选件安装器；**必须** `-IAcceptRisk` 才动手 | 中 |
| `toolchain/*.ps1` | 依赖体检／补装／离线包；只动本机运行时，不碰 profile | 低 |
| `configs/*.yml`、`configs/*.json` | 设置快照；纯文本、无凭据 | 低（但属「用户配置」，改前备份） |
| `docs/*.md`、根 `README.md`、`插件名单.md` | 派生物 | 低 |
| `LICENSE` | MIT；只覆盖本仓的清单、脚本与文档，不含任何插件代码 | 低（换许可证要全仓同意） |
| `.gitattributes` | `* -text`：索引里存的就是 CRLF 字节，不做 EOL 归一化 | 低（但加 `text=auto` 会把全仓标成 modified） |

### 2 不变量（违反即 bug）

- **INV-1 包数五处一致**：`counts.packages` == `packages.length` == `install.ps1` 的 `$pkgs` 条数 == `插件名单.md` 行数 == 根 README「插件总表」数据行数。
- **INV-2 id 集合自洽**：`counts.mountIds` == `mountIds.length`；`packages[].ids` 的并集 == `mountIds` 集合；无重复、无空串。
- **INV-3 启停相加**：`counts.enabled + counts.disabled` == `counts.mountIds`（当前 30 + 2 = 32）。
- **INV-4 可选件隔离**：`optional[].ids` 与 `mountIds[]` 无交集；`verify.ps1` 默认不核它们，只有 `-IncludeOptional` 才并入并把期望包数 +1。
- **INV-5 精确匹配**：验收用 `^\s*- id: <id>\s*$`；禁止 `-match`／`-like` 宽匹配（`id: univer` 会吃掉 `univer-viewer`）。
- **INV-6 装前回退点**：任何 `dsh plugin add` 之前必须备份 `package.json`、`pnpm-lock.yaml`、`pnpm-workspace.yaml`、`cordis.patch.yml`、`cordis.yml` 到 `.backup-<profile>-<ts>`。
- **INV-7 不锁版本**：安装标识只写包名（`file:`／`github:` 除外，属可选件与本地件）。
- **INV-8 仓库卫生**：Markdown 与 `.ps1` 用 CRLF；`configs/` 下由宿主自己写出的快照（`.yml`／`.json`）保留 LF 原样，**不要**做 EOL 转换；不写凭据、token、绝对用户路径；`toolchain/offline/*` 二进制不入库（仅 `README.md`）。
- **INV-9 不建库**：不得 `git init`；不得 `commit`／`push`／`tag` 除非作者当次明确授权。

### 3 标准命令

```powershell
# 依赖体检（只读）
pwsh -NoProfile -File .\toolchain\check-toolchain.ps1            # 末行 RESULT: OK / FAIL，FAIL 时 exit 1
# 补装（联网；-Offline 用 offline/ 里的本地包）
pwsh -NoProfile -File .\toolchain\setup-toolchain.ps1 [-Offline]
# 在联网机器预下载离线包（约 137 MB）
pwsh -NoProfile -File .\toolchain\fetch-offline.ps1
# 安装核心 20 个
pwsh -NoProfile -File .\plugin-manifest\install.ps1 -Profile desktop -DshCli <dsh.cmd>
# 验收（核心）
pwsh -NoProfile -File .\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -DshCli <dsh.cmd>
# 验收（含可选件）
pwsh -NoProfile -File .\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -DshCli <dsh.cmd> -IncludeOptional
# 验收＋真启动（额外核 did not activate，慢 20-40 秒）
pwsh -NoProfile -File .\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -DshCli <dsh.cmd> -BootProbe
# 可选件安装（无 -IAcceptRisk 只打印风险并 exit 2）
pwsh -NoProfile -File .\optional\purge\install.ps1 -Profile desktop -IAcceptRisk
```

### 4 改动规则（增删一个核心插件，按序做完 6 步）

1. `plugins.json`：改 `packages`、`mountIds`、`counts` 三个数字；用脚本改 JSON 再序列化（`JSON.stringify(obj, null, 2)`），**不要手写编辑大段 JSON**。
2. `install.ps1`：同步 `$pkgs`（INV-1），必要时改 usage 注释里的条数与 next steps 文案。
3. `plugins.json` 的 `counts` 自检：跑一遍 `node -e` 或等价脚本确认 INV-1/2/3 三条成立。
4. `插件名单.md`（一行一个包名）、根 `README.md` 插件总表、`docs/plugins.md` 对应条目——三处同步。
5. 跑 `verify.ps1`（真机、真 profile）到 `RESULT: OK`；没条件跑就**明确写出未验证**，不要声称通过。
6. 若属跨仓／改规则／删除／有争议，另写工作区留痕（`log/年-月/月-日.md` 四段骨架）。

可选件的增删另走 `optional[]`：把条目从 `packages`／`mountIds` 移出或移入，`counts` 相应变化，`verify.ps1` 不需要改（`-IncludeOptional` 自动读 `optional[]`）。

### 5 失败语义

| 现象 | 含义 | 处置 |
| --- | --- | --- |
| `RESULT: FAIL` 且某 id 计数 0 | 该插件没挂上（可能被兼容门禁静默拒挂） | 看 `dsh plugin list` 有无 `incompatible with`；按 `docs/troubleshooting.md` 处理 |
| `RESULT: FAIL` 且某 id 计数 >1 | id 被多包重复声明或 dump 里有重复 entry | 查 `pages` 与 profile `cordis.patch.yml` 重复条目 |
| `incompatible with` 非 0 | 版本与宿主不匹配 | 按 `docs/troubleshooting.md` 的换版本清单处理，别硬改 JSON |
| `packages listed : 19`（少 1） | 装漏或被别的 `add` 重算掉 | 重跑 `install.ps1`，它幂等 |
| `activation : 1`（`-BootProbe`） | 某个 entry 挂上了但 import 崩了（依赖导出被宿主收窄） | 看探针打印的 `failed to import` 原文；降级／升级该插件，或临时 `dsh plugin remove <包>` |
| `install.ps1` exit 1 | 至少一个包安装失败 | 看末尾 summary 的 tag，单独重装该包 |
| `optional/purge/install.ps1` exit 2 | 没给 `-IAcceptRisk` | 这是设计行为：先读 `optional/purge/README.md` 再决定 |
| `check-toolchain.ps1` RESULT: FAIL | 缺 pwsh 7／Python／pypdf | 跑 `setup-toolchain.ps1`（或离线包）后重查，**新开终端**再看 PATH |

验收只看末行 `RESULT: OK` 与 exit code；中间表格仅用于定位。任何「我改完了」的结论都必须附一条实测输出。
