<div align="center">

# DSH 插件清单

**21 个实测在用的 DSH 第三方插件 —— 清单、安装脚本、验收脚本与设置快照**

![baseline](https://img.shields.io/badge/baseline-DSH%200.2.2--rc.5-blue?style=flat-square)
![platform](https://img.shields.io/badge/platform-Windows%2010%2F11-0078D4?style=flat-square)
![shell](https://img.shields.io/badge/shell-PowerShell%207-5391FE?style=flat-square)
![packages](https://img.shields.io/badge/packages-21-2ea44f?style=flat-square)
![mount ids](https://img.shields.io/badge/mount%20ids-37-2ea44f?style=flat-square)

[快速开始](#快速开始) · [目录结构](#目录结构) · [插件总表](#插件总表) · [设置快照](#设置快照) · [故障排查](docs/troubleshooting.md)

</div>

---

## 这是什么

一台 Windows 11 机器上实测在用的 DSH（DeepSeek Harness）第三方插件集合，做成**可以照着跑就能装、装完能自验**的三件套，外加一份可选的设置快照。

基线：DSH 桌面版 `0.2.2-rc.5`、Windows 11 22631、PowerShell 7.7.0、单 profile（`desktop`），2026-12-03 实测——**21 个包 / 37 个挂载 id（35 启用 + 2 停用）**。

## 为什么不是一份 `package.json`

三个真实约束决定了这里的结构：

1. **`add` 一条会重算整棵依赖**，可能顺带升级别的插件 → 安装前必须先做回退点。
2. **装得上 ≠ 挂得上**：新版宿主有兼容门禁，`add` 成功仍可能在启动时被**静默拒挂** → 必须有独立的验收步骤，认挂载 id 不认返回码。
3. **不锁版本**：插件与宿主版本强耦合，锁死反而装不上 → 安装命令只写包名，装时取与当前宿主匹配的最新版。

## 目录结构

```text
02-DSH插件清单/
├─ README.md                       ← 本文件（仓库入口）
├─ 插件名单.md                      ← 21 个包名，一行一个
├─ plugin-manifest/                ← 事实层 + 执行层 + 验证层
│  ├─ plugins.json                 ← 台账：包 → 挂载 id → 用途 → 上游
│  ├─ install.ps1                  ← 逐条安装（只写包名，装前做回退点）
│  ├─ verify.ps1                   ← 逐 id 精确核对，打印 RESULT: OK
│  └─ README.md                    ← 两个脚本的参数、行为与通过标准
├─ configs/                        ← 设置快照（纯文本，不含凭据）
│  ├─ README.md                    ← 三条搬迁路线与落点
│  ├─ DSH-插件安装清单.md           ← 自足版安装原文（细节都在这里）
│  ├─ cordis.patch.yml             ← profile 覆盖全量（29 条）
│  ├─ cordis.patch.plugins-only.yml← 只含插件条目（14 条，推荐）
│  ├─ status-rotator.config.json
│  ├─ cost-meter.config.json
│  ├─ whale-widget.json
│  └─ billion-context.config.json
└─ docs/
   ├─ plugins.md                   ← 21 个插件逐条详解
   └─ troubleshooting.md           ← 常见失败与处置
```

## 快速开始

**1. 装**

```powershell
cd plugin-manifest
pwsh -NoProfile -File .\install.ps1 -Profile desktop `
  -DshCli 'C:\Program Files\DSH\resources\runtime\cli\bin\dsh.cmd' `
  -PurgeTarball 'https://github.com/kingcharleslzy-ai/dsh-purge/releases/download/v<版本>/dsh-purge-community-<版本>.tgz'
```

普通 `dsh web` profile 去掉 `-DshCli` 与 `-PurgeTarball` 即可。国内镜像默认开（`-Registry ''` 关闭）。

**2. 重启宿主**

桌面版退出整个应用再启动；普通 profile 重启 `dsh web`。第 10 条 `dsh-status-rotator` 首次装完**必须**重启一次。

**3. 验**

```powershell
pwsh -NoProfile -File .\verify.ps1 -Profile desktop -TwinProfile `
  -DshCli 'C:\Program Files\DSH\resources\runtime\cli\bin\dsh.cmd'
```

看到 `RESULT: OK` 才算装完。

## 插件总表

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
| 21 | `dsh-purge-community` | `dsh-purge` 等 5 条 | 提示词／规则清洗与管理、演练台、unrestricted 预设（不在 npm） |

上游仓库、每个包的完整 id 列表与备注见 [`plugin-manifest/plugins.json`](plugin-manifest/plugins.json)；逐条说明见 [`docs/plugins.md`](docs/plugins.md)。

**不要装**宿主自带的 7 个 bundle（`@deepseek-ai/dsh-base`、`@deepseek-ai/dsh-web-app` 与 5 个 `@deepseek-ai/dsh-experimental-*`）——不是因为它们坏，是因为 npm 的 `latest` 标签停在上一代，命令行装会拉旧代核心包，要装就走插件管理器（实测与理由见 `docs/plugins.md` 末三节）；**已淘汰** 4 个（`dsh-ppt`、`dsh-office-tools`、`@zhtx2026/dsh-pdf`、`@vectorize-io/hindsight-coding-agents`）。

## 设置快照

`configs/` 装的是「插件设置」而不是插件本体，三条路线：

| 路线 | 内容 | 适用 |
| --- | --- | --- |
| A | 整份 `cordis.patch.yml`（29 条） | 宿主版本相同，要连界面／模型／权限一起复原 |
| B | `cordis.patch.plugins-only.yml`（14 条／13 个 id） | **推荐**：只碰插件条目 |
| C | 四个插件自有配置文件 | 最保守：只恢复那几个插件的偏好 |

落点与逐文件说明见 [`configs/README.md`](configs/README.md)。该目录**不含任何凭据**，`apiKey` 均为空串。

## 验收标准

`verify.ps1` 只在三条同时成立时打印 `RESULT: OK`：

- 37 个挂载 id 在 `--dump-config` 里**各恰好 1 行**；
- `dsh plugin list` 全程无 `incompatible with`；
- `packages listed : 21`。

手动核对时**别用宽匹配**：`id: univer` 会把 `univer-viewer` 也算进去；整份 dump 的行数随宿主浮动，只认 id。

## 文档

| 文档 | 内容 |
| --- | --- |
| [`plugin-manifest/README.md`](plugin-manifest/README.md) | 两个脚本的参数、行为、`plugins.json` 字段、维护要点 |
| [`configs/README.md`](configs/README.md) | 设置快照的六个文件、三条路线、落点、不要抄什么 |
| [`configs/DSH-插件安装清单.md`](configs/DSH-插件安装清单.md) | 自足版安装原文：装什么／怎么装／怎么验／各插件前置细节 |
| [`docs/plugins.md`](docs/plugins.md) | 21 个插件逐条：挂载 id、用途、上游、踩坑点 |
| [`docs/troubleshooting.md`](docs/troubleshooting.md) | 常见现象 → 原因 → 处置，含强制豁免与换宿主版本清单 |

## 基线

| 项 | 值 |
| --- | --- |
| 宿主 | DSH 桌面版 `0.2.2-rc.5` |
| 系统 | Windows 11 22631（x64） |
| Shell | PowerShell 7.7.0（`pwsh`） |
| profile | `desktop`（单 profile） |
| 实测 | 2026-12-03；21 包／37 挂载 id（35 启用 + 2 停用） |

## 不含什么

为了可以公开分享，本仓刻意不含：`DSH_HOME` 绝对路径与用户名、任何 token／API key、代理地址、插件数据目录内容、会话记录、记忆数据库。所有路径与版本以 `<P>`、`<版本>`、`<安装目录>` 表示。

## 声明

本仓只含清单、安装与验收脚本、设置快照，**不含任何插件代码**。各插件版权与许可归其上游作者，安装即从上游取包。基线数据来自单机实测，版本升级后请按 [`docs/troubleshooting.md`](docs/troubleshooting.md) 的清单重验。