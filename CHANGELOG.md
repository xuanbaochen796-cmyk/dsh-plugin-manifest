# 变更记录

格式：`## vX.Y.Z — YYYY-MM-DD` + 变更；版本号跟 git tag 对齐，未发布内容记在 `## Unreleased`。**每节标题下一行必须写 `tested-with: DSH <版本>`**（可多值），规则见 `CONTRIBUTING.md` §6。

## v3.1.0 — 2026-12-22
tested-with: DSH 0.3.0-rc.4（现有 desktop 已装集合经 -TwinProfile -BootProbe 实测通过；非全新安装）

### 清单与现行运行态（2026-12-22）

- 新增核心件 `dsh-skydive@0.3.0`，挂载 id `cua-flow`；核心清单由 18 包／30 id 更新为 **19 包／31 id（29 启用＋2 停用）**。角色是官方 CUA 之上的电脑操作加速层，默认预览、后台需显式、`drive` 逐步审批；权限字段来自当天仅对 skydive 的静态扫描，不是运行期沙箱结论。`plugin-manifest/install.ps1` 的硬编码包顺序同步。
- 本机当前为 DSH 桌面版 `0.3.0-rc.4`，运行态列表核对到 21 个已启用第三方包＝核心 19＋已装可选 `dsh-boot-suite@2.16.20`、`dsh-purge-community@1.8.21`；`@copylee/dsh-computer-use` 未装。已更新的主要版本包括 `dsh-ops@0.5.11`（跨平台支持，修复 rc.4 加载）、`billion-context@0.1.219`、`dsh-cost-meter@1.9.120`、`dsh-mnemon@0.5.72`、`dsh-univer-office@0.8.2`、`dsh-free-search@1.3.7` 等。这里记录的是当日观察，不是全版本兼容承诺。
- `billion-context@0.1.219` 仍接管压缩，但包内 patch 现在同时停用宿主原生自动压缩与 `command-compact`；`bili-compaction-gate` 不能单独关，要取回原生压缩应移除整个 bundle。删除旧文档中把 `/compact` 当作仍可用、以及 `BILI_NATIVE_DSH=0` 可切回原生的说法（当前包未检出该开关）。
- `dsh-ops@0.5.11` 文档改为跨平台（Windows/Linux x64、macOS arm64/x64；Windows 可选 Bash/PowerShell payload），更新当前配置键；`dsh-purge-community@1.8.21` 适配 rc.4，安装不等于应用宿主补丁，当前不自动应用补丁、不自动重启，仍保留独立高风险门。
- `host-compat.ps1` 的 verified 加入 `0.3.0-rc.4`；`configs/install-snapshot.baseline.json` 更新为 2026-12-22 在 rc.4 对现有 desktop 已装集合实测的 21 个精确版本（19 核心＋已装可选 `dsh-boot-suite@2.16.20`、`dsh-purge-community@1.8.21`，37 id）。旧 rc.2 两阶段历史基线原文归档为 `configs/install-snapshot.baseline-2026-12-16.json`。`tests/manifest.Tests.ps1` 分别断言现行 rc.4 集合与归档 rc.2 集合，不再把现行锁当作历史 rc.2。

### 文档与配置快照

- 按当前 desktop profile 刷新 `configs/cordis.patch.yml`（33 条／32 个有效 id）、`cordis.patch.plugins-only.yml`（18 条／17 个 id，含插件相关宿主条目及未装 copylee 的可选配置）、`billion-context.config.json`（新增 `nudgeGrowthTokens: 70000`）、`cost-meter.config.json`（新汇率缓存与 `goQuota.useCliLogin: false`，继续剔除 `prices` 和用量账目）、`whale-widget.json`（仅 `updatedAt`）。未发现需迁入的非占位凭据；`status-rotator.config.json` 已相同不改。
- 同步根 `README.md`、`docs/plugins.md`、`docs/plugin-configs.md`、`docs/compat.md`、`docs/troubleshooting.md`、`configs/README.md`、`plugin-manifest/README.md`、`optional/` 与安全审查记录：补齐同日最终的真实验收证据、现行／归档基线、静态审查边界；保留已发布旧版变更节与归档旧基线原文，不把静态扫描或启动验收写成完整安全审计。

### 真实验收与审查规则补全（2026-12-22 续）

- **真实探针已完成，不是只改文档**：`plugin-manifest/verify.ps1 -Profile desktop -TwinProfile -BootProbe -DshCli <桌面 0.3.0-rc.4 CLI> -OptionalName @('dsh-boot-suite','dsh-purge-community')` 返回 `RESULT: OK`。manifest 21 包／37 id；missing／extra／drift 均 0，mount 检查通过；boot `ready`、stable、alive、HTTP OK；activation 0、import failures 0、unresolved bundles 0。`-TwinProfile` 复制真实 desktop 配置到临时 `desktop-verify`，以 junction 复用现有已装 `node_modules`，随后清理。6 条非阻断 patch 警告为 5 条 `redteam-*` 与 1 条未装 `copylee-computer-use`。**范围仍是现有已装集合的验收，不是重新执行安装器、干净环境全新安装或 GUI 逐项点验。**
- **规则补洞**：`CONTRIBUTING.md` 与 `docs/OPTIONAL_PLUGIN_SECURITY.md` 明确——自 2026-12-22 起，每个新增第三方插件无论进入核心还是可选，均须有独立安全记录；该文档沿用 `OPTIONAL_` 文件名只是链接兼容，实际覆盖核心与可选。已有核心 18 包多数仅有权限元数据、未逐条立档的历史欠账在文档中如实列明，不补写虚假结论。
- **`dsh-skydive@0.3.0` 独立记录**：结论为有限通过（Conditional），置信度中低。依据为已安装包静态权限面（19 个代码文件＝17 JS＋2 Swift，修正台账原先“24 JS”计数错误）与 rc.4 实际加载验收。记录明确继承宿主 CUA 高权限、窗口文字／可选截图经宿主 LLM 路由进入模型上下文、提示注入与默认预览／显式后台／逐步确认边界、macOS 语音可选子进程、许可证未确认及 README 非商业声明；未做全包逐行审计、独立漏洞检索或运行期沙箱，不升级已有其他插件安全结论。
## v3.0.0 — 2026-12-16
tested-with: DSH 0.3.0-rc.2

### 清单与可选件

- 依据 2026-12-16 在独立测试 profile `0.3.0-rc.2` 的实测：先按当时清单默认安装 19 个核心包（含 `@copylee/dsh-computer-use`）／31 个挂载 id，BootProbe 通过；再加 `dsh-boot-suite@2.16.18`、`dsh-purge-community@1.8.9` 两个可选件，全量 21 包／37 id 仍通过。据此把 `@copylee/dsh-computer-use` 从核心清单移入可选件：现行核心 18 包／30 挂载 id（28 启用＋2 停用），可选 3 条／7 个 id，全量仍为 21 包／37 个 id。理由：宿主 0.3.0-rc.2 已内置官方电脑操控插件，本第三方插件不再是核心必需；仅按需安装，不与官方插件在同一实例同时启用。
- 新增 `optional/computer-use/install.ps1` 与 README；`plugins.json` 的 `counts`、`baseline`、`mountIds`、`optional[]` 同步，并以 `permissionAudit.installVerification` 单独记录安装验证；原 `method` 的静态扫描口径不变：权限标签来自 2026-12-15 对 0.2.2-rc.5 profile 的旧版本扫描，未对新版本重扫。`plugin-manifest/lib/host-compat.ps1` 将 0.3.0-rc.2 列为已验证宿主。
- `configs/install-snapshot.baseline.json` 收录实测安装的 21 个精确版本（按最终归类为 18 核心＋3 可选；测试时 copylee 仍安装在核心内），`source` 写明两阶段命令及“未单独重装或重跑纯核心 18 包”；`tests/manifest.Tests.ps1` 同步宿主、基线、安装验证元数据断言。
- `README.md`、`plugin-manifest/README.md`、`optional/README.md`、`optional/purge/`、`docs/plugins.md`、`docs/plugin-configs.md`、`docs/compat.md`、`configs/README.md`、`docs/troubleshooting.md` 更新计数、宿主基线与可选件说明；配置快照保留 `copylee-computer-use` 条目并注明未安装时会报 `patch: entry not found`。
- 记录 `0.3.0-rc.3` 为已知不兼容宿主：`dsh-ops@0.5.8` 的 `engines.dsh` 不含 rc.3，且 rc.3 profile 的 `@deepseek-ai/schemastery@3.18.5` 低于 `dsh-better-sidebar@0.35.1`、`dsh-univer-office@0.8.0`、`dsh-rewind-plugin@0.28.0` 声明的 `>=3.20`／`^3.20.0`；安装门禁默认拒绝，已回退并停在 rc.2。`tests/manifest.Tests.ps1` 增加对应断言。
- 实机口径与限制：`verify.ps1 -BootProbe` 真启动独立 profile 的 headless 宿主并核挂载、就绪后存活与 HTTP，不是桌面 GUI 逐项点验。全量运行时有 5 条 `dsh-purge-community` 的旧 `redteam-*` patch 非阻断警告，5 个 purge 挂载 id 均已加载；首轮默认安装因临时进程 PATH 缺全局 npm 目录报 `pnpm is not recognized`，仅在该进程临时补 PATH 后重跑成功，未改系统 PATH。
- 修复 Windows 传统代码页的控制台上 `verify.ps1` 调用 `dsh plugin list` 时把 UTF-8 树形输出（`├──`／`└──`）按本地代码页误解码、导致“解析出 0 个包”而误判 FAIL 的问题：在脚本入口把 `[Console]::OutputEncoding` 与 `$OutputEncoding` 设为无 BOM UTF-8；`tests/manifest.Tests.ps1` 增加接线断言。此项由 2026-12-16 发布闸门真机 `-TwinProfile -BootProbe` 复测发现并修复（本机 PowerShell 7.7.1 控制台代码页 936）。

## v2.3.0 — 2026-12-15
tested-with: DSH 0.2.2-rc.5

### 校验与脚本

- `verify.ps1`：`-OptionalName` 现在**覆盖** `-IncludeOptional`（不再取并集），未知可选包名直接报错；`dsh plugin list` 解析出 0 个包或空输出时 `install` 判 FAIL，不再静默放过；可选件选择与列表解析抽到 `plugin-manifest/lib/selection.ps1` 以便单测。
- `lib/boot-probe.ps1`：`ready` 之后若 HTTP 健康检查未取得 `ok`（日志没有该行，或请求失败/超时）记失败；`tests/boot-probe.Tests.ps1` 把结尾判定移到全部用例之后，并新增 `-InjectFailure` 自测确认后段失败仍会 `RESULT: FAIL` 且 exit 1。
- `install.ps1`：宿主版本用 `Get-DshVersionToken` 严格从 `dsh --version` 输出提取 SemVer token，提取不到按空串处理（进入 untested），避免把整段横幅当版本号。

### 权限元数据与已验证基线

- `plugin-manifest/plugins.json`：19 个核心包补充 `permissions`（`fs` / `net` / `exec` / `credentials` / `modifiesHost` / `evidence`），顶层新增 `permissionAudit` 说明扫描方法、标签与限制。来源为 2026-12-15 对已安装运行文件的静态源码扫描，非运行期沙箱结论。
- 新增 `configs/install-snapshot.baseline.json`：2026-12-15 在宿主 DSH 0.2.2-rc.5 桌面 profile 实测通过的版本组（19 核心＋2 可选），可直接作为 `-LockFile`；默认安装仍为 latest。

### 文档与自检

- `README.md`、`plugin-manifest/README.md`、`configs/README.md`：同步 `-OptionalName` 覆盖语义、零包解析与 HTTP 未测即失败、可作锁文件的基线、权限元数据口径；“已验证”限定为该宿主×插件版本组，安装前的 5 文件备份只是配置回退点、不是完整回滚；INV-8 明确 LF 例外清单。
- `docs/plugins.md` 的 copylee-computer-use 配置示例改为 `workMode: efficient`；`optional/purge/install.ps1` 注释中的核心包数 20→19。
- `tests/manifest.Tests.ps1` 增补选择器、版本 token、权限字段、基线文件、README 与 `插件名单.md` 顺序一致性断言；CI 增补行尾检查与 tag／CHANGELOG 对应检查。

## v2.2.2 — 2026-12-14
tested-with: DSH 0.2.2-rc.5

### 文档／配置快照

- 同步本机配置快照：`configs/billion-context.config.json` 加入 `compress.maxContextLimit: "50%"` 与 `dsh.contextTab: false`；`configs/cordis.patch.yml` 移除 `llm-deepseek-account`、`copylee-computer-use` 的 `workMode` 改为 `efficient`、末尾补 `locale`（`preference: zh`）；`configs/cordis.patch.plugins-only.yml` 同步 `workMode` 并更新快照日期；`configs/cost-meter.config.json` 按 `ledger.json` 的 `config` 块更新（仍剔除 `prices`）。
- 计数口径修正：核心包 20→19、挂载 id 32→31（29 启用／2 停用）；同步 `configs/README.md`、`docs/plugin-configs.md` 及说明。
- `configs/README.md` 澄清 6 个配置件中 5 个由宿主写出、`cordis.patch.plugins-only.yml` 是同源摘出件（保持 LF）。

## v2.2.1 — 2026-12-08
tested-with: DSH 0.2.2-rc.5

### 修复（判定加严）

- 可选件与锁文件解耦：`Get-LockProblems` 增加 `-AllowExtra`，`install.ps1` 与 `verify.ps1` 都把 `optional[]` 的包名传进去——核心锁不再因为「可选件没写进锁」判缺项，也不会因为「锁里写了可选件」判多余。
- 装了但没点名的可选件不再算 `extra`：只把不认识的名字判成多余，点名之外的可选件降级为一行 `note ... (out of scope)`，也不计入期望包数（`install : listed 21 (20 in scope, expected 20)`）。
- 启动探针补两层健康检查：`ready` 之后再等 3 秒确认进程仍存活，并用日志里的 `dsh web: http` 做一次 5 秒超时、不走代理的请求；`stable exited` 与 `http fail` 都记入失败，判定仍在 `lib/boot-probe.ps1`。
- 孪生 profile 拆除后复核 `node_modules` junction 已消失，仍在则抛错停下（不加 `Remove-Item -Recurse`）。
- `install.ps1` 新增 `-NoSnapshot`；`-SnapshotPath ''` 不再被文档当作「不写」（实际会回退默认路径）。
- `toolchain/check-toolchain.ps1` 对「够用但低于实测线」的组合打警告（pwsh < 7.4／python < 3.11／pypdf < 7.0.0），结论仍是 OK。

### 文档

- README 与 `plugin-manifest/README.md` 同步：锁的范围（只锁核心 19 包）、`-NoSnapshot`、探针的存活与 HTTP 判据、`install` 行的 `in scope` 口径。
- 已知限制新增：`dsh plugin list` 报的版本可能滞后于 `node_modules`（实测 billion-context：list 0.1.218 / 目录 0.1.219），锁要按 `list` 生成，否则假报 drift。
- `toolchain/offline/README.md` 说明 `SHA256SUMS.txt` 只证传输完整，不证来源可信。
- `docs/compat.md` §5 的「唯一可复现的版本快照」改为「可回放的直接依赖快照」。
- `docs/plugins.md` 记下 `dsh-free-search` 的 `web_fetch` 未做 SSRF 白名单（上游行为，本仓不含其源码）。

## v2.2.0 — 2026-12-07
tested-with: DSH 0.2.2-rc.5

### 修复（判定加严）

- `verify.ps1` 孪生 profile 拆除改为失败即停：junction 没能删掉时抛错退出，不再让 `Remove-Item -Recurse` 穿过 junction 删掉真实 profile 的 `node_modules`。
- `verify.ps1 -LockFile` 真正执行锁校验：调用 `Get-LockProblems`，缺项／空版本／多余／重复都计入 `install` 判定并打印 `lock : problems N`；此前只读不校验，问题锁会静默通过。
- `verify.ps1` 的 `--dump-config` 增加退出码与空文件检查：dump 失败不再当作「文件存在即成功」。
- `.gitignore` 的 `dump-config-after.yml` 去掉根锚定：从 `plugin-manifest/` 里跑 `verify.ps1` 生成的 dump 也会被忽略。
- `toolchain/check-toolchain.ps1` 探完所有 Python 再判定：PATH 上先出现旧版本不再掩盖后面合格的解释器。
- `toolchain/setup-toolchain.ps1` 改按版本判断：pwsh < 7.0、python < 3.10、pypdf < 5.0.0 都视为需要安装／升级，不再「命令存在就不动」。
- `tests/manifest.Tests.ps1` 无 git 时回退为文件遍历：ZIP 解压环境不再因 `git` 缺失中止整套。

### 口径

- `dsh-boot-suite` 的 `risk` 由 `none` 改为 `low`：只换观感属实，但源码未审计、运行时未实测，写 `none` 与安全档案矛盾。
- 版本策略措辞改为「取注册表当时的最新发布版，装完由宿主门禁验证兼容性」：不再暗示会按宿主自动挑版本。
- 两个可选件安装脚本打印的验收命令改用 `-OptionalName <包名>`；boot-suite 那行补上缺失的一层 `..\`。

## v2.1.0 — 2026-12-07
tested-with: DSH 0.2.2-rc.5

### 验收（判定加严）

- `verify.ps1` 改为**按名核对** `dsh plugin list`：逐行解析 `├── 包名@版本`，分别报告缺失包、多余包与版本 drift；此前只数 `N packages`，少装一个、多装一个可以互相抵消而判定通过。
- 新增 `-OptionalName <包名…>`：可选件可以逐个选择，装 purge 不再被要求连 boot-suite 一起装（`-IncludeOptional` 仍是全选）。
- `-LockFile` 也接到 `verify.ps1`：给了锁文件即逐包比对版本，drift 计入 `install` 判定。

### 安装（判定加严）

- `-LockFile` 变严格：缺项、多项、空版本、重复项在**建回退点之前**列出并中止（exit 1），不再静默回退 latest。解析与校验抽到 `plugin-manifest/lib/lock.ps1`。
- 新增宿主版本预检（`plugin-manifest/lib/host-compat.ps1`）：`verified`（0.2.2-rc.5）／`incompatible`（0.2.3-alpha.4）／`untested`；已知不兼容直接拒绝，要装须加 `-AllowIncompatibleHost`；未验证宿主打警告继续。
- 快照新增 `hostCompat`、`lockFile`、`locksTransitiveDependencies: false`，明确「只锁直接依赖，不是逐字节重建」。
- 顺序调整为：宿主预检 → 锁校验 → 回退点 → 安装；预检失败不在 profile 里留任何痕迹。

### 修复

- `lib/boot-probe.ps1`：`import failures` 被记录两次，`Problems` 出现重复条目。

### 文档

- `docs/plugin-configs.md` 核心数 20 → 19；`docs/compat.md` 顶部加历史基线说明（20 包是 2026-12-06 的实测事实，数字不改）。
- `plugin-manifest/README.md`、根 `README.md`、`CONTRIBUTING.md` 同步新开关、新判定与锁文件硬规则。

## v2.0.0 — 2026-12-07
tested-with: DSH 0.2.2-rc.5

### 安全与验收

- `verify.ps1` 的启动探针改为**失败关闭**：判定抽到 `lib/boot-probe.ps1`，未知状态／空日志／超时／提前退出／缺 `dsh web: http`／`failed to import`／无法解析的 bundle 一律算失败；不达 `ready` 时打印 `log tail:`，未激活条目打印其 `Error:` 原文。此前只看 `activation` 计数，处于 `timeout`／`exited`／状态缺失时仍可能判过。
- 探针在 `-TwinProfile` 下启动**孪生 profile**：桌面版 profile 由 Electron 独占、CLI 无法启动；孪生与真 profile 共用 `node_modules` junction。
- `verify.ps1` 输出拆成 `install`／`mount`／`boot`／`overall` 四行，不再把所有事实压成一个 `RESULT`。
- 新增 `tests/boot-probe.Tests.ps1`（16 条判定矩阵，覆盖 ready／timeout／exited／状态缺失／状态未知／空日志／无 ready 标记／activation 异常／import 失败／探针未启用）与 `tests/manifest.Tests.ps1`（25 项清单不变量＋绝对路径／密钥扫描）。
- 新增 `.github/workflows/ci.yml`：在 `windows-latest` 上跑上面两套测试、全量 `.ps1` 语法解析、JSON 解析与仓库级凭据扫描。

### 安装可复现性

- `install.ps1` 每次安装后写 `install-snapshot.json`（profile、模式、registry、`dsh --version`、每个包的实际版本与是否装上），默认落在本次回退点目录。
- 新增 `-LockFile`：读取快照（或手写 `{ "packages": { "<name>": "<version>" } }`），按 `包名@版本` 安装；结果与锁定值不一致时打印 drift 并以 exit 2 结束。默认仍是动态装最新兼容版。

### 插件集合（破坏性）

- 核心清单 20 包／32 挂载 id → **19 包／31 挂载 id**：`dsh-boot-suite` 移出核心，改为无风险可选件（`optional/boot-suite/`）。
- `optional[]` 增加 `risk` 字段：`dsh-boot-suite` = `none`，`dsh-purge-community` = `high`；新增 `optional/README.md` 作为两类可选件的索引。
- `install.ps1` 移除 `-PurgeTarball`：可选件改由各自目录的 `install.ps1 -IAcceptRisk` 安装。

### 文档与合规

- 新增 `DISCLAIMER.md`、`SECURITY.md`、`CONTRIBUTING.md`、`docs/OPTIONAL_PLUGIN_SECURITY.md`、`.github/ISSUE_TEMPLATE/`、`.github/PULL_REQUEST_TEMPLATE.md`、`.github/workflows/ci.yml`。
- README 增加「风险与限制」入口与安全文档链接；`CONTRIBUTING.md` 新增版本号与发布规则（§6）。

## v1.1.0 — 2026-12-06
tested-with: DSH 0.2.2-rc.5、0.2.3-alpha.4（`dsh-better-sidebar` 在后者上 import 失败，见 `docs/compat-0.2.3-alpha.4.md`）

- 兼容性审查：20 个包 × DSH 0.2.2-rc.5 与 0.2.3-alpha.4 两代宿主，记录于 `docs/compat*.md`。
- `verify.ps1` 增加 `-BootProbe`（初版）：headless 启动 profile，抓 `did not activate`。
- README 按 GitHub 官方规范重排：单一 H1、两部分结构、自动锚点、获取帮助与维护者小节。
- 加 `LICENSE`（MIT）与 `.gitattributes`；去掉绝对用户路径。
- 历史重写：移除 `univer演示/` 与 `_脚本/` 的历史内容，`.git` 3.8 MB → 264 KB（回退点 bundle 见工作区 `DR/workspace-dr/`）。

## v1.0.0 — 2026-12-06
tested-with: DSH 0.2.2-rc.5

- 首版：19＋1 插件清单（当时 20 包／32 id）、`install.ps1`／`verify.ps1`、`configs/` 设置快照、`docs/` 逐条说明。
- `toolchain/`：依赖体检（pwsh 7 / Python / pypdf）与断网兜底（`fetch-offline.ps1`、`setup-toolchain.ps1`）。
- `optional/purge/`：把 `dsh-purge-community` 单独拎出，附风险说明与 `-IAcceptRisk` 门。
- README 拆成「给人看」与「给 LLM／Agent 看」两部分。
