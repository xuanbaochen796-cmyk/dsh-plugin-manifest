<div align="center">

# DSH 插件清单

**19 个实测在用的 DSH 第三方插件 ＋ 3 个可选件 —— 清单、安装脚本、验收脚本与设置快照**

![runtime](https://img.shields.io/badge/runtime-DSH%200.3.0--rc.4-blue?style=flat-square)
![platform](https://img.shields.io/badge/platform-Windows%2010%2F11-0078D4?style=flat-square)
![shell](https://img.shields.io/badge/shell-PowerShell%207-5391FE?style=flat-square)
![packages](https://img.shields.io/badge/packages-19-2ea44f?style=flat-square)
![mount ids](https://img.shields.io/badge/mount%20ids-31-2ea44f?style=flat-square)
![optional](https://img.shields.io/badge/optional-3-orange?style=flat-square)
![version](https://img.shields.io/badge/version-3.1.0-blue?style=flat-square)

[快速开始](#快速开始) · [插件总表](#插件总表) · [可选件](#可选件默认不装) · [目录结构](#目录结构) · [设置快照](#设置快照) · [获取帮助](#获取帮助) · [给 LLM 与 Agent 的部分](#第二部分给llm与agent看) · [故障排查](docs/troubleshooting.md)

</div>

> **定位**：DSH 第三方插件的实测清单——装什么、怎么装、装完怎么验（Windows 10/11 ＋ PowerShell 7）。
> **状态**：核心 19 包／31 个挂载 id（29 启用 + 2 停用）；可选件 3 个（低风险 `dsh-boot-suite`、低风险 `@copylee/dsh-computer-use`，高风险 `dsh-purge-community`）；最新发布为 `v3.1.0`（2026-12-22）：纳入 `dsh-skydive`、完成 rc.4 现有已装集合的孪生验收并补全安全审查规则；详见 [CHANGELOG.md](CHANGELOG.md)。
> **入口**：本文（上半给人看、下半给 LLM／Agent 看）→ `plugin-manifest/`（安装与验收脚本）→ `plugin-manifest/plugins.json`（清单源）。

> 本文件分两部分：**上半给人看**（这是什么、怎么装、装了什么、怎么验）；**下半给 LLM／Agent 看**（文件地图、不变量、命令、改动规则、失败语义）。只想知道怎么装，看上半就够。

---

## 第一部分：给人看

### 这是什么

一台 Windows 11 机器上实测在用的 DSH（DeepSeek Harness）第三方插件集合，做成**照着跑就能装、装完能自验**的三件套，外加一份可选的设置快照。

**当前运行快照与验收（2026-12-22）**：DSH 桌面版 `0.3.0-rc.4`（Windows 11 22631、PowerShell 7.7.1、profile `desktop`）。核心 19 个包／31 个挂载 id（29 启用＋2 停用），其中 `dsh-skydive@0.3.0` 新进入核心，挂载 `cua-flow`；`dsh-ops@0.5.11`、`billion-context@0.1.219`、`dsh-purge-community@1.8.21` 等版本已更新。桌面 profile 实际启用 21 个第三方包＝核心 19＋已装可选件 `dsh-boot-suite@2.16.20`、`dsh-purge-community@1.8.21`；`@copylee/dsh-computer-use` 本机未装。同日以本仓 `verify.ps1 -Profile desktop -TwinProfile -BootProbe -DshCli <桌面 CLI> -OptionalName @('dsh-boot-suite','dsh-purge-community')` 实测：**`RESULT: OK`**，manifest 21 包／37 id，missing／extra／drift 均 0，boot `ready` 且存活、HTTP 检查通过，activation／import failures／unresolved bundles 均为 0。孪生验收复用现有已装包，**不是全新安装**；有 6 条非阻断旧 patch entry 警告。

历史实测保留：2026-12-16 在 DSH `0.3.0-rc.2` 上两阶段安装/BootProbe 通过（当时 19 包含 copylee，后加两可选成全量 21）；之后把 copylee 移入可选件，v3.0.0 归类为 18 核心＋3 可选。该旧 21 包记录已原样归档为 [`configs/install-snapshot.baseline-2026-12-16.json`](configs/install-snapshot.baseline-2026-12-16.json)，不再是现行默认锁。`0.3.0-rc.3` 曾实测不兼容；现行 rc.4 验收范围见[基线](#基线)。

### 它解决什么问题

DSH 的第三方插件是散的：包散在 npm 与 GitHub，装法各不相同，版本又和宿主强耦合。想复刻一台机器的插件环境，通常要翻几十个上游 README，把同样的坑踩一遍。

这个仓把「一台机器上真实在跑的东西」固化成三件事：

- **一份台账**：19 个包、31 个挂载 id、上游地址、用途、坑点，全落在一个 JSON 里；
- **一套脚本**：装（先做回退点）、验（认挂载 id 不认返回码）、查依赖（含断网兜底）；
- **一份快照**：插件设置与 `cordis.patch.yml` 的纯文本副本，不含凭据。

**适用**：Windows 上用 DSH 桌面版、想一次装齐或迁移到新机器的人。**不适用**：其他平台、其他宿主版本——先看 [`docs/compat.md`](docs/compat.md) 的版本矩阵。

### 风险与限制（先读）

- **收录不等于安全**：这里的「收录」只表示「在某台机器上实测跑起来了」，不是安全审计结论。每个插件的代码由它自己的上游作者维护，本仓不含任何插件代码。
- **第三方代码跑在你的账号下**：安装即从 npm／GitHub 取包，插件能读你 profile 里的配置、会话与工作区文件。装了不信任的插件，等价于把那部分权限交给它。核心 19 个包的权限元数据（`permissions`：文件范围／网络／子进程／凭据／是否改宿主清单）记录在 [`plugin-manifest/plugins.json`](plugin-manifest/plugins.json)。原 18 包多数来自 2026-12-15 对桌面 profile（0.2.2-rc.5）的静态源码扫描；新增 `dsh-skydive@0.3.0` 于 2026-12-22 单独静态扫描，其余版本升级没有全部重扫。2026-12-16 在 0.3.0-rc.2 上完成两阶段安装与启动验证；2026-12-22 在 0.3.0-rc.4 的现有 desktop 安装集合上以孪生 profile 完成真实 BootProbe（21 包／37 id 通过），但未做全新安装。两次都只证明可安装/加载，不把验证扩写成安全认证。**不是**运行期沙箱或安全审计结论：经 shell、桌面控制、依赖或原生代码获得的间接能力可能被低估。插件安全审查记录（[`docs/OPTIONAL_PLUGIN_SECURITY.md`](docs/OPTIONAL_PLUGIN_SECURITY.md)，文件名沿用历史）现覆盖核心与可选件：`dsh-skydive@0.3.0` 已有独立记录，结论为有限通过（Conditional，中低置信度）；其余多数核心包只有权限扫描元数据，历史核心包尚未逐条立档，不冒称完整审计。
- **可选件默认不装，风险分档**：`dsh-boot-suite` 只换观感、不改宿主文件；`@copylee/dsh-computer-use` 是第三方桌面操控（宿主 0.3.0-rc.2 起已内置官方电脑操控插件，本插件不再是核心必需，仅按需安装，不要与官方插件同实例同时启用；不改宿主指令层与宿主文件，但桌面控制属于高权限能力）；`dsh-purge-community` 不在 npm；当前 `1.8.21` 已装并适配 rc.4，但显式启用／应用宿主补丁时才改写宿主指令层或写 shim／override，安装本身不自动应用；升级后需按版本重验，旧版曾发生卸载残留（`risk: high`），**必须逐项确认**，不接受「一次性总授权」。低风险（`risk: low`）指不改宿主指令层与宿主文件，源码均未审计。见 [`optional/README.md`](optional/README.md)。
- **没有可用性承诺**：单人维护，无 SLA。CI 只跑静态与单元检查（语法、清单不变量、探针判定矩阵），**不能替代**真机 `verify.ps1 -BootProbe`。
- **责任与法律边界**：[`DISCLAIMER.md`](DISCLAIMER.md) 写明本仓担保什么、不担保什么；许可证是 MIT。免责声明不能免除法律强制规定的责任，也不构成法律意见——商用或对外分发前请自行做合规判断。
- **安全问题走私密渠道**：[`SECURITY.md`](SECURITY.md)，不要先开公开 Issue。

### 为什么不是一份 `package.json`

三个真实约束决定了这里的结构：

1. **`add` 一条会重算整棵依赖**，可能顺带升级别的插件 → 安装前必须先做回退点。
2. **装得上 ≠ 挂得上**：新版宿主有兼容门禁，`add` 成功仍可能在启动时被**静默拒挂** → 必须有独立的验收步骤，认挂载 id 不认返回码。
3. **默认不锁版本，锁是可选项**：插件与宿主版本强耦合，锁死反而装不上 → 安装命令只写包名，装时取注册表当时的最新发布版，装完由宿主门禁验证兼容性；要换机复现再把安装快照交给 `-LockFile`（只锁直接依赖，不是完整可复现环境）。[`configs/install-snapshot.baseline.json`](configs/install-snapshot.baseline.json) 现记录 2026-12-22 在 DSH `0.3.0-rc.4` 上实测通过的 21 个精确版本（19 核心＋已装可选 `dsh-boot-suite`、`dsh-purge-community`），可显式传给 `-LockFile` 固定直接依赖；它来自现有 desktop 安装集合的孪生验收，不是全新安装的可复现承诺。历史 rc.2 的两阶段实测组归档在 [`configs/install-snapshot.baseline-2026-12-16.json`](configs/install-snapshot.baseline-2026-12-16.json)。默认安装仍是 latest。

### 快速开始

**0. 查环境**（有 PowerShell 7、Python 3.10+、pypdf 就跳过；缺的用 `setup-toolchain.ps1` 装，断网机器用 `fetch-offline.ps1` 预下载）

```powershell
cd toolchain
pwsh -NoProfile -File .\check-toolchain.ps1        # 末行 RESULT: OK 即齐
```

**1. 装核心 19 个**

```powershell
cd ..\plugin-manifest
pwsh -NoProfile -File .\install.ps1 -Profile desktop `
  -DshCli 'C:\Program Files\DSH\resources\runtime\cli\bin\dsh.cmd'
```

普通 `dsh web` profile 去掉 `-DshCli` 即可。国内镜像默认开（`-Registry ''` 关闭）。脚本先校宿主版本（已知不兼容直接拒绝，`-AllowIncompatibleHost` 可强装）与锁文件（给了 `-LockFile` 时必须覆盖全部 19 个包），再把 5 个配置文件备份到 `.backup-desktop-<时间戳>`。这 5 个文件只是**配置回退点**，不等于完整回滚：它不会自动卸载新装的插件，也不包含 pnpm 依赖目录。

**2. 重启宿主**

桌面版退出整个应用再启动；普通 profile 重启 `dsh web`。第 10 条 `dsh-status-rotator` 首次装完**必须**重启一次。

**3. 验**

```powershell
pwsh -NoProfile -File .\verify.ps1 -Profile desktop -TwinProfile `
  -DshCli 'C:\Program Files\DSH\resources\runtime\cli\bin\dsh.cmd'
```

看到 `RESULT: OK` 才算装完。装了可选件就加 `-IncludeOptional`（全选）或 `-OptionalName <包名>`（只算点名的那几个）；`-OptionalName` 覆盖 `-IncludeOptional`（两个都写时只算点名的，未知包名直接报错）；锁定安装过再加 `-LockFile <锁文件>` 核版本。

判定现在分四行：`install`（逐包名核对，报缺失／多余／版本 drift；解析出 0 个包也判失败）／`mount`（31 个 id 各 1 行、无 `incompatible`）／`boot`（启动探针）／`overall`。默认不跑探针，`boot` 行会写 `probe not run`，`overall` 不含它。探针一旦运行，`ready` 后 3 秒存活与 `dsh web: http` 5 秒内可达都必须实测通过；状态 `ready` 但没取到 HTTP 健康（含日志里没有可请求 URL）判 FAIL，不会降成 skipped。

想连「挂上了但 import 崩了」一起核，再跑一次（多花 20–40 秒，会真启动一个临时 profile）：

```powershell
pwsh -NoProfile -File .\verify.ps1 -Profile desktop -TwinProfile `
  -DshCli 'C:\Program Files\DSH\resources\runtime\cli\bin\dsh.cmd' -BootProbe
```

装了可选件再加 `-IncludeOptional`；点名可选件用 `-OptionalName`，它覆盖 `-IncludeOptional`（两个都写时只算点名的，未知名称直接报错）。

### 插件总表

| # | 安装标识 | 挂载 id | 用途 |
| --- | --- | --- | --- |
| 1 | `dsh-whale-widget` | `dsh-whale-widget` | 余额小鲸鱼挂件（余额／今日用量／峰谷定价／泡泡音效） |
| 2 | `dshmarket` | `dsh-market` | 插件市场 GUI |
| 3 | `dsh-better-sidebar` | `better-sidebar` | 侧边栏增强 |
| 4 | `dsh-context` | `dsh-context` | 上下文占用面板 ＋ `/context` |
| 5 | `dsh-prompt-enhance` | `prompt-enhance` | 提示词增强 |
| 6 | `billion-context` | `bili-native`、`bili-compaction-gate` | 上下文管理与压缩（接管压缩；当前版本同时停用宿主原生自动压缩与 `/compact`） |
| 7 | `@michengai/dsh-archive-manager` | `ui-workspace-archive-manager` | 会话归档 |
| 8 | `dsh-free-search` | `web-search-free` | 免 API key 搜索 provider（接管宿主 `web` 节） |
| 9 | `dsh-univer-office` | `univer` | Office／Univer 读写、截图、打印 PDF（需真 Chrome；约 226 MB） |
| 10 | `dsh-status-rotator` | `status-rotator` | 状态栏文案轮换（首次装完要重启） |
| 11 | `dsh-cost-meter` | `cost-meter` | 成本统计面板与配额条 |
| 12 | `dsh-mnemon` | `mnemon-bundle` 等 11 条 | 分层记忆（运行时记忆／项目档案／记忆空间） |
| 13 | `@michengai/dsh-btw` | `michengai-btw` | 一次性只读旁问 `/btw` |
| 14 | `dsh-ops` | `dsh-ops` | 跨平台 Bash／PowerShell 7 ＋ Rust 高速读写检索工具面（Windows 下为可选 Bash/PowerShell payload） |
| 15 | `dsh-rewind-plugin` | `dsh-rewind-plugin` | 同窗口对话回退（↶ `/rewind` `/undo`） |
| 16 | `@changfenhuang/dsh-genui` | `genui` | 生成式 UI（`dsh-ui` 围栏：表格／图表／表单／mermaid／3D） |
| 17 | `@michengai/dsh-skills-manager` | `skills-manager` | 技能管理面板 |
| 18 | `dsh-unlag` | `dsh-unlag`、`hmr` | 桌面端刷新按钮 |
| 19 | `dsh-skydive` | `cua-flow` | 电脑操作加速：流式指令、批量动作、预览与观察（依赖宿主官方 CUA） |

上游仓库、每个包的完整 id 列表与备注见 [`plugin-manifest/plugins.json`](plugin-manifest/plugins.json)；逐条说明见 [`docs/plugins.md`](docs/plugins.md)。

**不要装**宿主自带的 7 个 bundle（`@deepseek-ai/dsh-base`、`@deepseek-ai/dsh-web-app` 与 5 个 `@deepseek-ai/dsh-experimental-*`）——不是因为它们坏，是因为 npm 的 `latest` 标签停在上一代，命令行装会拉旧代核心包，要装就走插件管理器（实测与理由见 `docs/plugins.md` 末三节）；**已淘汰** 4 个（`dsh-ppt`、`dsh-office-tools`、`@zhtx2026/dsh-pdf`、`@vectorize-io/hindsight-coding-agents`）。

### 可选件：默认不装

可选件按风险分两类：**低风险**（`risk: low`）不改宿主指令层与宿主文件，但源码未审计——其中电脑操控仍属高权限能力；**高风险**（`risk: high`）会动宿主指令层。默认都不装。

#### 低风险 · `dsh-boot-suite`（开机动画）

挂载 id：`dsh-boot-suite`。只影响桌面 App 的启动动画、聊天背景与 iframe 启动模板，**不改任何宿主文件**；不想要开机动画就不装。

- 文档：[`optional/boot-suite/README.md`](optional/boot-suite/README.md)
- 安装：`pwsh -NoProfile -File .\optional\boot-suite\install.ps1 -Profile desktop`
- 装完验收：`verify.ps1 ... -OptionalName dsh-boot-suite`

#### 低风险 · `@copylee/dsh-computer-use`（第三方电脑操控，可选）

挂载 id：`copylee-computer-use`。第三方 Windows 桌面操控工具面（键鼠／窗口／截图／剪贴板等）。宿主 `0.3.0-rc.2` 起已内置官方电脑操控插件，本插件不再是核心必需，仅在需要按 App 授权／圈画／宏等扩展时按需安装；不要与官方电脑操控插件在同一实例同时启用。不改宿主指令层与宿主文件，但桌面控制属于高权限能力（源码未审计）。

- 文档：[`optional/computer-use/README.md`](optional/computer-use/README.md)
- 安装：`pwsh -NoProfile -File .\optional\computer-use\install.ps1 -Profile desktop`
- 装完验收：`verify.ps1 ... -OptionalName '@copylee/dsh-computer-use'`

#### 高风险 · `dsh-purge-community`（提示词清洗）

`dsh-purge-community`（挂载 id：`dsh-purge`、`dsh-purge-redteam`、`dsh-purge-presets`、`dsh-purge-redteam-store`、`dsh-purge-redteam-ui`）——提示词／规则清洗与管理、演练台、unrestricted 预设。

它**不在核心 19 条里**，因为代价与核心插件不同：可在面板显式应用宿主补丁、涉及指令层与备份/回滚，且不在 npm。当前 1.8.21 不会在安装后自动应用宿主补丁或自动重启；已装用户仍应读风险并单独核验，不能因升级而默认放宽风险门。**装前先读风险与免责**：

- 文档：[`optional/purge/README.md`](optional/purge/README.md)（法律风险、安装风险、声明）
- 安装：`pwsh -NoProfile -File .\optional\purge\install.ps1 -Profile desktop -IAcceptRisk`（不带 `-IAcceptRisk` 只打印风险摘要并退出）
- 装完验收：`verify.ps1 ... -OptionalName dsh-purge-community`

### 目录结构

```text
02-DSH插件清单/
├─ README.md                       ← 本文件（仓库入口）
├─ 插件名单.md                      ← 19 个包名，一行一个
├─ plugin-manifest/                ← 事实层 + 执行层 + 验证层
│  ├─ plugins.json                 ← 台账：包 → 挂载 id → 用途 → 上游；optional[] 存可选件
│  ├─ install.ps1                  ← 逐条安装（只写包名，装前做回退点）
│  ├─ verify.ps1                   ← 逐 id 精确核对，打印 RESULT: OK
│  └─ README.md                    ← 两个脚本的参数、行为与通过标准
├─ optional/                      ← 可选件，默认都不装
│  ├─ README.md                    ← 三类可选件的索引（两类低风险、一类高风险）
│  ├─ boot-suite/                  ← 低风险：开机动画（README.md ＋ install.ps1）
│  ├─ computer-use/                ← 低风险：第三方电脑操控（README.md ＋ install.ps1）
│  └─ purge/                       ← 有风险：dsh-purge-community（README.md 风险与声明 ＋ install.ps1）
├─ toolchain/                      ← 依赖体检与补装（pwsh 7 / Python / pypdf）
│  ├─ check-toolchain.ps1          ← 只查不改，末行 RESULT: OK / FAIL
│  ├─ setup-toolchain.ps1          ← 联网补装（-Offline 用本地安装包）
│  ├─ fetch-offline.ps1            ← 在联网机器预下载安装包到 offline/
│  └─ offline/README.md            ← 离线包清单与校验；安装包本体不入库
├─ configs/                        ← 设置快照（纯文本，不含凭据）＋已验证版本基线
│  ├─ README.md                    ← 三条搬迁路线与落点
│  ├─ install-snapshot.baseline.json ← 现行已验证版本组（2026-12-22，rc.4，19 核心＋2 可选；供 -LockFile，不是宿主配置）
│  ├─ install-snapshot.baseline-2026-12-16.json ← 历史 rc.2 实测归档（不改写的历史证据）
│  ├─ cordis.patch.yml             ← profile 覆盖全量（33 条，2026-12-22）
│  ├─ cordis.patch.plugins-only.yml← 只含插件相关条目（18 条／17 个 id，2026-12-22）
│  ├─ status-rotator.config.json
│  ├─ cost-meter.config.json
│  ├─ whale-widget.json
│  └─ billion-context.config.json
└─ docs/
   ├─ plugins.md                   ← 插件逐条详解（19 条 + 可选件一节）
   ├─ plugin-configs.md            ← 各插件的配置位置、前置细节与三条参考原理
   └─ troubleshooting.md           ← 常见失败与处置
```

### 设置快照

`configs/` 装的是「插件设置」而不是插件本体，三条路线：

| 路线 | 内容 | 适用 |
| --- | --- | --- |
| A | 整份 `cordis.patch.yml`（33 条） | 宿主版本相同，要连界面／模型／权限一起复原 |
| B | `cordis.patch.plugins-only.yml`（18 条／17 个 id，含可选件与宿主配合条目） | **推荐**：只碰插件条目 |
| C | 四个插件自有配置文件 | 最保守：只恢复那几个插件的偏好 |

落点与逐文件说明见 [`configs/README.md`](configs/README.md)。该目录**不含任何凭据**，`apiKey` 均为空串。

### 验收标准

`verify.ps1` 打印四行判定，只有 `overall : OK` 才算装完：

| 行 | 判据 | 失败含义 |
| --- | --- | --- |
| `install` | 19 个核心包**逐个按名核对**（缺失／多余都算失败）；`-IncludeOptional` 21、`-OptionalName` 按点名加（**覆盖** `-IncludeOptional`），装了但没点名的可选件算范围外（只打一行 `note`，不判失败）；`dsh plugin list` 解析出 0 个包或空输出直接判 FAIL；给了 `-LockFile` 时还要求核心包版本一致，未入锁的可选件只打软警告 | 装漏、被别的 `add` 重算掉，或锁的版本已漂移 |
| `mount` | 31 个挂载 id 在 `--dump-config` 里**各恰好 1 行**（`-IncludeOptional` 时再加可选件 7 条）；`dsh plugin list` 无 `incompatible with` | 被兼容门禁静默拒挂 |
| `boot` | `-BootProbe` 时：真启动一次，状态必须是 `ready`，`ready` 后 3 秒进程仍存活，`dsh web: http` 能在 5 秒内取到，`did not activate` 为 0，`failed to import` 为 0；`ready` 了却没取到 HTTP 健康（含日志无 URL）判 FAIL，只有未跑探针才 skipped | 挂上了但启动时崩了，或起得来又立刻退出 |
| `overall` | 上面三项（未跑探针时两项）全 OK | —— |

`boot` 是**失败关闭**的：探针没拿到 `ready`、日志为空、状态行缺失或无法识别，一律算失败；没加 `-BootProbe` 时它显示 `probe not run (-BootProbe off) -> not checked`，`overall` 不把「没检查」当通过。

手动核对时**别用宽匹配**：`id: univer` 会把 `univer-viewer` 也算进去；整份 dump 的行数随宿主浮动，只认 id。

### 文档

| 文档 | 内容 |
| --- | --- |
| [`plugin-manifest/README.md`](plugin-manifest/README.md) | 两个脚本的参数、行为、`plugins.json` 字段、维护要点 |
| [`optional/README.md`](optional/README.md) | 三类可选件的索引：低风险（boot-suite、computer-use）与高风险（purge） |
| [`optional/boot-suite/README.md`](optional/boot-suite/README.md) | 低风险可选件：开机动画的装／卸与回退 |
| [`optional/computer-use/README.md`](optional/computer-use/README.md) | 低风险可选件：第三方电脑操控的装／验／卸与高权限说明 |
| [`optional/purge/README.md`](optional/purge/README.md) | 有风险可选件：法律风险、安装风险、声明与卸载 |
| [`toolchain/README.md`](toolchain/README.md) | 依赖体检／补装／离线包的用法 |
| [`configs/README.md`](configs/README.md) | 设置快照与已验证版本基线（7 个文件）、三条路线、落点、不要抄什么 |
| [`docs/plugin-configs.md`](docs/plugin-configs.md) | 各插件的配置位置与前置细节、门禁／热挂载／选型理由 |
| [`docs/plugins.md`](docs/plugins.md) | 19 个插件逐条 + 三类可选件：挂载 id、用途、上游、踩坑点 |
| [`docs/troubleshooting.md`](docs/troubleshooting.md) | 常见现象 → 原因 → 处置，含强制豁免与换宿主版本清单 |
| [`docs/compat-0.2.3-alpha.4.md`](docs/compat-0.2.3-alpha.4.md) | 0.2.3-alpha.4 实测：dsh-ops 门禁豁免、better-sidebar 失败、首屏授权动画（历史快照） |
| [`docs/compat.md`](docs/compat.md) | 版本兼容性审查：历史 20 包 × 两代宿主矩阵、engines／exports 两道门、升级 checklist（2026-12-06），附 2026-12-16 DSH 0.3.0-rc.2 实测记录与 2026-12-22 rc.4 孪生 BootProbe 记录 |
| [`DISCLAIMER.md`](DISCLAIMER.md) | 责任与使用边界：本仓担保什么、不担保什么、免责声明不能做什么 |
| [`SECURITY.md`](SECURITY.md) | 漏洞报告渠道（私密 Advisory 优先）、响应阶段、安全边界与不在范围 |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | 收录门槛与 9 步流程、脚本硬规则、本地自检、发布由维护者执行 |
| [`CHANGELOG.md`](CHANGELOG.md) | 按版本记录的变更（v3.1.0／v3.0.0／v2.3.0／v2.2.2／v2.2.1／v2.2.0／v2.1.0／v2.0.0／v1.1.0／v1.0.0），每节带 `tested-with: DSH <版本>` |
| [`docs/OPTIONAL_PLUGIN_SECURITY.md`](docs/OPTIONAL_PLUGIN_SECURITY.md) | 插件安全审查记录（文件名沿用历史，范围覆盖核心与可选件）：来源、权限、网络、许可、结论与置信度；`dsh-skydive@0.3.0` 独立建档，其余历史核心欠账如实列明 |

### 基线

| 项 | 值 |
| --- | --- |
| 宿主 | 现行真实验收：DSH `0.3.0-rc.4`（desktop 已装集合，经临时孪生 profile）；历史两阶段实测：DSH `0.3.0-rc.2`（独立测试 profile） |
| 系统 | Windows 11 22631（x64） |
| Shell | PowerShell 7.7.1（`pwsh`） |
| profile | 2026-12-22 当前 `desktop`（验收用 `desktop-verify` twin，测试后已清理）；2026-12-16 历史为独立测试 profile `0.3.0-rc.2`（测试后已清理，本机现行 desktop 保留自己的配置） |
| 历史实测 | 2026-12-16；先默认 19 包（当时核心仍含 copylee）／31 id，再全量 21 包／37 id（v3.0.0 归类为 18 核心＋3 可选），两次 BootProbe 均 ready |
| 现行实测（2026-12-22） | DSH `0.3.0-rc.4` desktop：核心 19 包／31 id（含 `dsh-skydive@0.3.0`）＋已装可选 `dsh-boot-suite@2.16.20`、`dsh-purge-community@1.8.21`，共 21 包／37 id；`verify.ps1 -Profile desktop -TwinProfile -BootProbe` 点名两个可选件后 `RESULT: OK`，missing／extra／drift 为 0、激活 0、import failures 0、unresolved bundles 0，boot ready 且存活与 HTTP 通过。复用现有已装包，未做全新安装 |
| 已验证版本组（现行） | 2026-12-22 在 DSH `0.3.0-rc.4` 实收的 21 个精确版本（19 核心＋2 已装可选）见 [`configs/install-snapshot.baseline.json`](configs/install-snapshot.baseline.json)；可作为现行 `-LockFile` 输入，只钉直接依赖且不保证全新环境可装。历史 2026-12-16 rc.2 两阶段实测的 21 包装原始归档在 [`configs/install-snapshot.baseline-2026-12-16.json`](configs/install-snapshot.baseline-2026-12-16.json)，不再代表现行 19 核心 |

> **现行验收边界**：本次真启动的是 `desktop` 的孪生 profile；脚本复制配置并把 `node_modules` 以 junction 指向已安装包，`finally` 已清理。非全新安装、非干净重装、非 GUI 逐项点验，也不是权限沙箱；6 条非阻断 patch 警告（5 条 redteam-*／1 条未装 copylee）。

> **已知不兼容：DSH `0.3.0-rc.3`。** 2026-12-16 更新到 rc.3 后实测：`dsh-ops@0.5.8` 的 `engines.dsh` 不含 rc.3，且 rc.3 profile 把 `@deepseek-ai/schemastery` 锁在 `3.18.5`，低于 `dsh-better-sidebar@0.35.1`、`dsh-univer-office@0.8.0`、`dsh-rewind-plugin@0.28.0` 声明的 `>=3.20`／`^3.20.0`。已回退 rc.2；`host-compat.ps1` 默认拒绝 rc.3，等上游适配后再试，别用 `-AllowIncompatibleHost` 硬升。

### 不含什么

为了可以公开分享，本仓刻意不含：`DSH_HOME` 绝对路径与用户名、任何 token／API key、代理地址、插件数据目录内容、会话记录、记忆数据库、安装包二进制（`toolchain/offline/*` 已 gitignore）。所有路径与版本以 `<P>`、`<版本>`、`<安装目录>` 表示。

### 获取帮助

装不上、验不过，先查 [`docs/troubleshooting.md`](docs/troubleshooting.md) 与 [`docs/compat.md`](docs/compat.md) 的版本矩阵；仍无解再提 Issue。提之前请附四样东西，缺一样基本无法定位：

1. `verify.ps1` 的完整输出（末行 `RESULT:` 与 exit code）；
2. `dsh --version` 与宿主安装方式（桌面版／`dsh web`）；
3. 出问题的包名，以及 `dsh plugin list` 里对应的那一行（有 `incompatible with` 就贴原文）；
4. 复现命令与结果（`docs/compat.md` §6 有模板）。

本仓是单人维护的个人实测记录：CI 只跑语法、清单不变量与探针判定矩阵，替代不了真机 `verify.ps1 -BootProbe`；不承诺响应时间。

### 维护者

| 项 | 值 |
| --- | --- |
| 维护 | xuan（单人） |
| 更新触发 | 宿主升级、插件换代、踩到新坑 |
| 最近发布 | **v3.1.0**（2026-12-22）：核心加入 `dsh-skydive@0.3.0`（19 包／31 id），现有 desktop 已装集合 21 包／37 id 通过 DSH 0.3.0-rc.4 孪生 BootProbe，更新已验证版本基线并把独立安全记录要求扩大到全部新增第三方插件；上一版 v3.0.0（2026-12-16）适配 rc.2 并把 `@copylee/dsh-computer-use` 移入低风险可选件；版本号规则见 `CONTRIBUTING.md` §6 |
| 贡献 | 欢迎 Issue 与 PR；改清单前先读第二节 §4 的六步，否则 INV-1～INV-3 必破 |

### 声明

本仓只含清单、安装与验收脚本、设置快照，**不含任何插件代码**。各插件版权与许可归其上游作者，安装即从上游取包。可选件另有独立声明，见 [`optional/purge/README.md`](optional/purge/README.md)。基线数据来自单机实测，版本升级后请按 [`docs/troubleshooting.md`](docs/troubleshooting.md) 的清单重验。

完整的责任与使用边界见 [`DISCLAIMER.md`](DISCLAIMER.md)：本仓不对任何第三方插件的行为、许可或数据处置作担保；可选件的风险另见各自的 `README.md`。

许可证：[`LICENSE`](LICENSE) 为 MIT，覆盖本仓的清单、脚本与文档；它不改变任何插件的上游许可，也不覆盖 `optional/purge/` 那份独立声明。

---

## 第二部分：给LLM与Agent看

> 目标：任何 Agent 读完这几节就能**安全地改这个仓**——知道哪份文件是权威、改一处必须连带改哪几处、什么算改动成功、失败了看哪里。

### 0 权威顺序

1. `plugin-manifest/plugins.json` —— 唯一事实源（包 → 挂载 id → 用途 → 上游 → 权限元数据；`counts`；`optional[]`；`mountIds[]`；`bundledNotToAdd[]`；`retired[]`；`permissionAudit`）。
2. `plugin-manifest/install.ps1`、`plugin-manifest/verify.ps1` —— 可执行事实；脚本行为与 JSON 冲突时以脚本实际行为为准，并判定 JSON 过期。
3. 其余 Markdown —— 派生物，只做解释；与 1、2 冲突时改文档，不改事实源。
4. 旧 `configs/DSH-插件安装清单.md`（2026-12-03 的 21 条自足版）已于 2026-12-06 删除：独有的配置细节并入 `docs/plugin-configs.md`，正文只在 Git 历史与工作区回收站里可查，**不作为现行清单**。

### 1 文件地图

| 路径 | 角色 | 改动代价 |
| --- | --- | --- |
| `plugin-manifest/plugins.json` | 事实层；`counts` 必须与数组长度自洽；`permissions[]`/`permissionAudit` 是静态源码扫描元数据（非运行期沙箱结论） | 高：任何增删都要连带改 4 处（见 §4） |
| `plugin-manifest/install.ps1` | 执行层；`$pkgs` 是**硬编码数组**，JSON 变了它必须手动同步 | 高 |
| `plugin-manifest/verify.ps1` | 验证层；读 JSON，逐个包名＋版本核对，再逐 id 精确计数 | 中 |
| `plugin-manifest/lib/boot-probe.ps1` | 启动探针的判定逻辑（纯函数，输入状态与日志文本，输出 `Passed`／`Problems`）；`verify.ps1` dot-source 它 | 中：改判定规则必须同步 `tests/boot-probe.Tests.ps1` |
| `tests/*.Tests.ps1` | 两套离线自检：`manifest.Tests.ps1`（清单不变量、权限/基线字段、选择器/版本解析与生成物顺序）、`boot-probe.Tests.ps1`（探针判定矩阵，含后段失败仍 exit 1） | 低：新增不变量时加断言 |
| `.github/workflows/ci.yml`、`.github/ISSUE_TEMPLATE/`、`.github/PULL_REQUEST_TEMPLATE.md` | CI 与协作模板；CI 跑语法、两套测试、JSON 解析、EOL 检查与 tag/CHANGELOG 对应检查 | 低 |
| `DISCLAIMER.md`、`SECURITY.md`、`CONTRIBUTING.md`、`CHANGELOG.md` | 责任边界／漏洞渠道／收录流程／变更记录 | 中：改流程要同步 §4 |
| `docs/OPTIONAL_PLUGIN_SECURITY.md` | 插件安全审查记录（文件名沿用历史，实际覆盖核心与可选件）；每个 `optional[]` 条目必须有独立记录，自 2026-12-22 起新增第三方插件无论进入核心还是可选都须先有记录 | 中：新增插件必须补；已有核心包的历史欠账已列明，补审时更新结论 |
| `plugins.json` 的 `optional[]` | 可选件台账；id 不得出现在 `mountIds[]` | 中 |
| `optional/purge/install.ps1` | 可选件安装器；**必须** `-IAcceptRisk` 才动手 | 中 |
| `toolchain/*.ps1` | 依赖体检／补装／离线包；只动本机运行时，不碰 profile | 低 |
| `configs/*.yml`、`configs/*.json` | 设置快照与已验证版本基线；纯文本、无凭据 | 低（但属「用户配置」，改前备份） |
| `docs/*.md`、根 `README.md`、`插件名单.md` | 派生物 | 低 |
| `LICENSE` | MIT；只覆盖本仓的清单、脚本与文档，不含任何插件代码 | 低（换许可证要全仓同意） |
| `.gitattributes` | `* -text`：索引里存的就是 CRLF 字节，不做 EOL 归一化 | 低（但加 `text=auto` 会把全仓标成 modified） |

### 2 不变量（违反即 bug）

- **INV-1 包数五处一致**：`counts.packages` == `packages.length` == `install.ps1` 的 `$pkgs` 条数 == `插件名单.md` 行数 == 根 README「插件总表」数据行数。
- **INV-2 id 集合自洽**：`counts.mountIds` == `mountIds.length`；`packages[].ids` 的并集 == `mountIds` 集合；无重复、无空串。
- **INV-3 启停相加**：`counts.enabled + counts.disabled` == `counts.mountIds`（当前 29 + 2 = 31）。
- **INV-4 可选件隔离**：`optional[].ids` 与 `mountIds[]` 无交集；`verify.ps1` 默认不核它们，只有 `-IncludeOptional`（全选）或 `-OptionalName`（点名）才并入，并按并入条数把期望包数加上去（当前 3 条）；`-OptionalName` 覆盖 `-IncludeOptional`，未知名称直接报错。装了就属于「范围外」，不算 `extra`、不计入期望包数；`-LockFile` 也不要求可选件入锁（入了不算多余，没入只打软警告）。
- **INV-5 精确匹配**：验收用 `^\s*- id: <id>\s*$`；禁止 `-match`／`-like` 宽匹配（`id: univer` 会吃掉 `univer-viewer`）。
- **INV-6 装前回退点**：任何 `dsh plugin add` 之前必须备份 `package.json`、`pnpm-lock.yaml`、`pnpm-workspace.yaml`、`cordis.patch.yml`、`cordis.yml` 到 `.backup-<profile>-<ts>`。这只是**配置文件**回退点，不等于完整回滚：不会自动卸载插件或恢复 pnpm 依赖内容。
- **INV-7 默认不锁版本**：安装标识只写包名（`file:`／`github:` 除外，属可选件与本地件）；要复现时用 `-LockFile` 把直接依赖的版本钉住——那是显式选择的锁定模式，不是默认行为；`configs/install-snapshot.baseline.json` 是一份已验证版本组，只用于显式锁定，不改变默认 latest。
- **INV-8 仓库卫生**：Markdown 与 `.ps1` 默认用 CRLF；固定用 LF 的例外：`.github/**`、`configs/*.json`、`configs/*.yml`、`plugin-manifest/plugins.json`、`插件名单.md`（`configs/whale-widget.json` 为单行无换行件）；禁止混合行尾（CI 检查）；不写凭据、token、绝对用户路径；`toolchain/offline/*` 二进制不入库（仅 `README.md`）。
- **INV-9 不建库**：不得 `git init`；不得 `commit`／`push`／`tag` 除非作者当次明确授权。

### 3 标准命令

```powershell
# 依赖体检（只读）
pwsh -NoProfile -File .\toolchain\check-toolchain.ps1            # 末行 RESULT: OK / FAIL，FAIL 时 exit 1
# 补装（联网；-Offline 用 offline/ 里的本地包）
pwsh -NoProfile -File .\toolchain\setup-toolchain.ps1 [-Offline]
# 在联网机器预下载离线包（约 137 MB）
pwsh -NoProfile -File .\toolchain\fetch-offline.ps1
# 安装核心 19 个
pwsh -NoProfile -File .\plugin-manifest\install.ps1 -Profile desktop -DshCli <dsh.cmd>
# 验收（核心）
pwsh -NoProfile -File .\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -DshCli <dsh.cmd>
# 验收（含可选件）
pwsh -NoProfile -File .\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -DshCli <dsh.cmd> -IncludeOptional
# 验收（只算点名的可选件）
pwsh -NoProfile -File .\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -DshCli <dsh.cmd> -OptionalName dsh-boot-suite
# 验收（按锁定文件核版本漂移）
pwsh -NoProfile -File .\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -DshCli <dsh.cmd> -LockFile <install-snapshot.json>
# 验收＋真启动（额外核 ready 后存活、HTTP 可达、did not activate；慢 20-40 秒）
pwsh -NoProfile -File .\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -DshCli <dsh.cmd> -BootProbe
# 按锁定文件装（记录过的版本快照；写法见 plugin-manifest/README.md）
pwsh -NoProfile -File .\plugin-manifest\install.ps1 -Profile desktop -LockFile <install-snapshot.json>
# 两套离线自检（不需要宿主，CI 跑的就是这两条）
pwsh -NoProfile -File .\tests\manifest.Tests.ps1                  # 末行 RESULT: OK，失败 exit 1
pwsh -NoProfile -File .\tests\boot-probe.Tests.ps1                # 末行 RESULT: OK
# 可选件 · 低风险（开机动画／第三方电脑操控，不带风险门）
pwsh -NoProfile -File .\optional\boot-suite\install.ps1 -Profile desktop
pwsh -NoProfile -File .\optional\computer-use\install.ps1 -Profile desktop
# 可选件 · 有风险（无 -IAcceptRisk 只打印风险并 exit 2）
pwsh -NoProfile -File .\optional\purge\install.ps1 -Profile desktop -IAcceptRisk
```

### 4 改动规则（增删一个核心插件，按序做完 6 步）

1. `plugins.json`：改 `packages`、`mountIds`、`counts` 三个数字；用脚本改 JSON 再序列化（`JSON.stringify(obj, null, 2)`），**不要手写编辑大段 JSON**。
2. `install.ps1`：同步 `$pkgs`（INV-1），必要时改 usage 注释里的条数与 next steps 文案。
3. `plugins.json` 的 `counts` 自检：跑一遍 `node -e` 或等价脚本确认 INV-1/2/3 三条成立。
4. `插件名单.md`（一行一个包名）、根 `README.md` 插件总表、`docs/plugins.md` 对应条目——三处同步。
5. 先跑 `tests/manifest.Tests.ps1` 与 `tests/boot-probe.Tests.ps1`（离线、秒级），再跑 `verify.ps1 -BootProbe`（真机、真 profile）到 `overall : OK`；没条件跑就**明确写出未验证**，不要声称通过。
6. 若属跨仓／改规则／删除／有争议，另写工作区留痕（`log/年-月/月-日.md` 四段骨架）。

可选件的增删另走 `optional[]`：把条目从 `packages`／`mountIds` 移出或移入，`counts` 相应变化，`verify.ps1` 不需要改（`-IncludeOptional` 全读、`-OptionalName` 点名，都直接读 `optional[]`）。

### 5 失败语义

| 现象 | 含义 | 处置 |
| --- | --- | --- |
| `RESULT: FAIL` 且某 id 计数 0 | 该插件没挂上（可能被兼容门禁静默拒挂） | 看 `dsh plugin list` 有无 `incompatible with`；按 `docs/troubleshooting.md` 处理 |
| `RESULT: FAIL` 且某 id 计数 >1 | id 被多包重复声明或 dump 里有重复 entry | 查 `pages` 与 profile `cordis.patch.yml` 重复条目 |
| `incompatible with` 非 0 | 版本与宿主不匹配 | 按 `docs/troubleshooting.md` 的换版本清单处理，别硬改 JSON |
| `install` 行报 `missing` | 装漏或被别的 `add` 重算掉 | 重跑 `install.ps1`，它幂等 |
| `install` 行报 `extra` | profile 里有不属于期望集合、也不是已知可选件的包 | 不该装就 `dsh plugin remove`；是可选件就加 `-OptionalName` 把它纳入（不打算纳入则本来就不会报 extra，只会有一行 `note`） |
| `install` 行报 `drift`（给了 `-LockFile`） | 实际版本与锁文件不一致 | 重装锁定版本，或确认后更新锁文件 |
| `activation : 1`（`-BootProbe`） | 某个 entry 挂上了但 import 崩了（依赖导出被宿主收窄） | 看探针打印的 `failed to import` 原文；降级／升级该插件，或临时 `dsh plugin remove <包>` |
| `boot : FAIL (state=timeout)` | 探针在超时内没看到 `dsh web: http`（首次启动慢、端口被占、宿主启动即崩） | 调大 `-BootTimeout` 重试；仍失败就看探针打印的日志尾部，按 `docs/troubleshooting.md` 处理 |
| `boot : FAIL (state=exited)`／`state 空` | 进程提前退出或状态行缺失 | 失败关闭：不看 activation 计数，直接按启动失败排查 |
| `boot probe` 打 `stable exited`／`http fail` | `ready` 之后 3 秒内进程退出，或 `dsh web: http` 5 秒内取不到 | 说明「起得来但活不住」：看日志尾部是否端口冲突、bundle 解析失败；把探针打印的 URL 手开一次确认 |
| `drift` 但 `node_modules` 里版本是对的 | `dsh plugin list` 报的版本可能滞后于实际目录 | 按 `dsh plugin list` 的输出重建锁；真实版本看 `node_modules/<包>/package.json`（已知限制，不是判定错误） |
| `install.ps1 -LockFile` exit 2 | 锁定模式下有包版本与快照不一致（版本漂移） | 这是设计行为：看 `version drift:` 警告行，决定重装锁定版本还是更新快照 |
| `install.ps1 -LockFile` exit 1（装之前） | 锁文件没覆盖全部核心包：缺项／多项／空版本／重复项 | 看逐行 `lock    :` 输出补齐或删掉多余项；脚本不会退回 latest |
| `install.ps1` 报 known-incompatible host | 宿主在该版本的已知不兼容名单里 | 换回已验证宿主（`verified` 当前含 0.2.2-rc.5、0.3.0-rc.2、0.3.0-rc.4）；rc.4 的通过是现有 desktop 安装集合经孪生 BootProbe，不等于全新安装已验证；确要试别的版本可加 `-AllowIncompatibleHost`，装完必须 `-BootProbe` |
| `tests/manifest.Tests.ps1` FAIL | 清单不变量被破坏（包数四处不一致、optional 泄漏、缺文档、出现绝对路径） | 按打印的 FAIL 项逐条修；它比 README 严格，别绕过 |
| `install.ps1` exit 1 | 至少一个包安装失败 | 看末尾 summary 的 tag，单独重装该包 |
| `optional/purge/install.ps1` exit 2 | 没给 `-IAcceptRisk` | 这是设计行为：先读 `optional/purge/README.md` 再决定 |
| `check-toolchain.ps1` RESULT: FAIL | 缺 pwsh 7／Python／pypdf | 跑 `setup-toolchain.ps1`（或离线包）后重查，**新开终端**再看 PATH |

验收只看末行 `RESULT: OK` 与 exit code；中间表格仅用于定位。任何「我改完了」的结论都必须附一条实测输出。
