# 变更记录

格式：日期 + 版本 + 变更。版本号跟 git tag 对齐；未发布内容记在 `Unreleased`。

## Unreleased

### 安全与验收

- `verify.ps1` 的启动探针改为**失败关闭**：判定抽到 `lib/boot-probe.ps1`，未知状态／空日志／超时／提前退出／缺 `dsh web: http`／`failed to import`／无法解析的 bundle 一律算失败；不达 `ready` 时打印 `log tail:`，未激活条目打印其 `Error:` 原文。
- 探针改为启动**孪生 profile**（`-TwinProfile` 时）：桌面版 profile 由 Electron 独占，CLI 无法启动；孪生与真 profile 共用 `node_modules` junction。
- `verify.ps1` 输出拆成 `install`／`mount`／`boot`／`overall` 四行，不再把所有事实压成一个 `RESULT`。
- 新增 `tests/boot-probe.Tests.ps1`（16 条判定矩阵）与 `tests/manifest.Tests.ps1`（25 项清单不变量＋绝对路径／密钥扫描）。（2026-12-07）

- **修复**：`verify.ps1` 的 `-BootProbe` 以前只看 `activation` 计数，探针处于 `timeout`／`exited`／状态缺失时仍可能判过；现在探针评估抽到 `plugin-manifest/lib/boot-probe.ps1`，按「状态必须为 `ready` + 日志可读 + `did not activate` 为 0 + `failed to import` 为 0」失败关闭，并把「安装／挂载／启动探测／整体」分开输出。
- 新增 `tests/boot-probe.Tests.ps1`：12 条断言覆盖 ready、timeout、exited、状态缺失、状态未知、空日志、无 ready 标记、activation 异常、import 失败、探针未启用等情形。
- 新增 `tests/manifest.Tests.ps1`：校验清单计数、id 唯一性、包 id 与 `mountIds` 一致、可选件与核心无交集、`install.ps1` 包列表顺序、`插件名单.md` 与 README 表行数、可选件审查记录与必备文件、以及绝对路径／密钥扫描。
- 新增 `.github/workflows/ci.yml`：在 `windows-latest` 上跑上面两套测试、全量 `.ps1` 语法解析、JSON 解析与仓库级凭据扫描。

### 安装可复现性（2026-12-07）

- `install.ps1` 每次安装后写 `install-snapshot.json`（profile、模式、registry、`dsh --version`、每个包的实际版本与是否装上），默认落在本次回退点目录。
- 新增 `-LockFile`：读取快照（或手写 `{ "packages": { "<name>": "<version>" } }`），按 `包名@版本` 安装；结果与锁定值不一致时打印 drift 并以 exit 2 结束。默认仍是动态装最新兼容版。

### 插件集合（2026-12-07）

- 核心清单 20 包／32 挂载 id → **19 包／31 挂载 id**：`dsh-boot-suite` 移出核心，改为无风险可选件（`optional/boot-suite/`）。
- `optional[]` 增加 `risk` 字段：`dsh-boot-suite` = `none`，`dsh-purge-community` = `high`；新增 `optional/README.md` 作为两类可选件的索引。

### 文档与合规（2026-12-07）

- 新增 `DISCLAIMER.md`、`SECURITY.md`、`CONTRIBUTING.md`、`docs/OPTIONAL_PLUGIN_SECURITY.md`、`.github/ISSUE_TEMPLATE/`、`.github/PULL_REQUEST_TEMPLATE.md`。
- README 增加「风险与限制」入口与安全文档链接。

## v1.1.0 — 2026-12-06

- 兼容性审查：20 个包 × DSH 0.2.2-rc.5 与 0.2.3-alpha.4 两代宿主，记录于 `docs/compat*.md`。
- `verify.ps1` 增加 `-BootProbe`（初版）：headless 启动 profile，抓 `did not activate`。
- README 按 GitHub 官方规范重排：单一 H1、两部分结构、自动锚点、获取帮助与维护者小节。
- 加 `LICENSE`（MIT）与 `.gitattributes`；去掉绝对用户路径。
- 历史重写：移除 `univer演示/` 与 `_脚本/` 的历史内容，`.git` 3.8 MB → 264 KB（回退点 bundle 见工作区 `DR/workspace-dr/`）。

## v1.0.0 — 2026-12-06

- 首版：19＋1 插件清单（当时 20 包／32 id）、`install.ps1`／`verify.ps1`、`configs/` 设置快照、`docs/` 逐条说明。
- `toolchain/`：依赖体检（pwsh 7 / Python / pypdf）与断网兜底（`fetch-offline.ps1`、`setup-toolchain.ps1`）。
- `optional/purge/`：把 `dsh-purge-community` 单独拎出，附风险说明与 `-IAcceptRisk` 门。
- README 拆成「给人看」与「给 LLM／Agent 看」两部分。
