# plugin-manifest

插件清单的**事实层 + 执行层 + 验证层**：一份 JSON 台账，两个 PowerShell 脚本。

- `install.ps1` 按台账逐条安装；`verify.ps1` 按台账逐条核对——**装完之后到底挂没挂上，只认后者**。
- 不改宿主文件、不写注册表、不动 `cordis.yml`；插件设置值一律留空由各插件默认。

## 文件

| 文件 | 角色 | 说明 |
| --- | --- | --- |
| `plugins.json` | 事实层 | 19 个包 → 挂载 id → 用途 → 上游 → 权限元数据（`permissions[]`、`permissionAudit`）；附 31 个挂载 id 平铺清单、3 个可选件（`optional[]`）、7 个宿主自带 bundle（不要装）、4 个已淘汰插件。2026-12-22 状态：19 包／31 id（29 启用＋2 停用），新增 `dsh-skydive@0.3.0` → `cua-flow`；最新发布为 `v3.1.0`（2026-12-22），含本次 rc.4 实测与安全记录规则更新 |
| `install.ps1` | 执行层 | 先校宿主版本与锁文件，再做回退点，然后逐条 `dsh plugin add`（默认只写包名，`-LockFile` 时写 `包名@版本`）；单条失败不中断 |
| `verify.ps1` | 验证层 | 读 `plugins.json`，按**包名与版本**核对 `dsh plugin list`（缺失／多余／drift 分别报；解析出 0 个包或空输出判 FAIL），再用 `--dump-config` 对 31 个挂载 id 逐个**精确计数**；可选件用 `-IncludeOptional`（全选）或 `-OptionalName`（逐个，覆盖 `-IncludeOptional`，未知名称报错）；`-LockFile` 按当前核心 19 包判锁（历史基线需按其历史集合理解，见下），未点名的可选件既不要求入锁也不算多余；桌面版用孪生 profile；`-BootProbe` 真启动一次核 `did not activate`，并在 `ready` 后查进程存活与 `dsh web: http` 可达（取不到即 FAIL） |

## 安装

```powershell
# 桌面版（-DshCli 换成你自己的 dsh.cmd 绝对路径）
pwsh -NoProfile -File .\install.ps1 -Profile desktop `
  -DshCli 'C:\Program Files\DSH\resources\runtime\cli\bin\dsh.cmd' `
  -Registry 'https://registry.npmmirror.com/'

# 普通 web profile
pwsh -NoProfile -File .\install.ps1 -Profile <P>
```

| 参数 | 默认 | 说明 |
| --- | --- | --- |
| `-Profile` | `desktop` | 目标 profile 名 |
| `-DshCli` | 自动查找 | `dsh.cmd` 绝对路径；未给时按 `Get-Command dsh` → `ProgramFiles` / `ProgramFiles(x86)` / `LOCALAPPDATA` 递归回退 |
| `-Registry` | `https://registry.npmmirror.com/` | 传 `''` 用官方 npm 源 |
| ~~`-PurgeTarball`~~ | — | 已移除：`dsh-purge-community` 改为可选件，见下一节 |
| `-BackupRoot` | profile 上级目录 | 回退点放在哪 |
| `-LockFile` | 空 | 锁定安装：读一份版本快照（本脚本写出的 `install-snapshot.json`，或 `{ "packages": { "包名": "版本" } }`），按 `包名@版本` 安装。**必须覆盖全部 19 个核心包**：缺项、空版本、重复项都会在动手前列出并中止；`optional[]` 里的可选件可以写进锁（不算多余），不写也不报错。现行参考 [`../configs/install-snapshot.baseline.json`](../configs/install-snapshot.baseline.json)：2026-12-22 在 DSH `0.3.0-rc.4` 对已装 desktop 集合做孪生 `-BootProbe` 通过的 21 个版本（19 核心＋2 已装可选），覆盖现行 19 核心；它复用已装包而非全新安装。历史 rc.2 两阶段实测组归档在 [`../configs/install-snapshot.baseline-2026-12-16.json`](../configs/install-snapshot.baseline-2026-12-16.json)（原始 18 核心＋3 可选，不含后入核心的 skydive），仅作历史复核，不能直接当现行 19 核心锁 |
| `-AllowIncompatibleHost` | 关 | 已知不兼容的宿主（如 0.2.3-alpha.4、0.3.0-rc.3）默认拒绝安装；确要试才加这个开关 |
| `-SnapshotPath` | 回退点目录下的 `install-snapshot.json` | 装完把**实际装上的版本**写成快照；传 `''` 等同没传，会回退到默认路径 |
| `-NoSnapshot` | 关 | 不写版本快照（版本自己管时用） |

脚本行为：

1. **先校宿主版本**：`lib/host-compat.ps1` 的 `Get-DshVersionToken` 先从 `dsh --version` 输出里严格提取版本 token（解析不出按空串处理，不会把整段横幅当版本号），再分成 `verified`（0.2.2-rc.5、0.3.0-rc.2、0.3.0-rc.4）、`incompatible`（0.2.3-alpha.4：better-sidebar 无法 import、dsh-ops 被 engines 拦；0.3.0-rc.3：dsh-ops@0.5.8 被 engines 拦，且 rc.3 profile hoist 的 @deepseek-ai/schemastery@3.18.5 低于 better-sidebar@0.35.1／univer-office@0.8.0／rewind-plugin@0.28.0 声明的要求，2026-12-16 已回退 rc.2）、`untested`。当前本机 `0.3.0-rc.4` 已于 2026-12-22 经现有 desktop 安装集合的孪生 `verify.ps1 -TwinProfile -BootProbe` 实测通过，已列入 verified；这不等于全新 profile 的干净安装验证。`incompatible` 直接抛错，除非加 `-AllowIncompatibleHost`；探针是否通过看真实 `overall : OK`。
2. **再校锁文件**（`-LockFile`）：`lib/lock.ps1` 检查缺项、多余项、空版本与重复项，任何一条都逐行列出并以 exit 1 结束——**不退回 latest**，也不建回退点。
3. 做回退点 `backup-<profile>-<yyyyMMdd-HHmmss>`，复制 `package.json`、`pnpm-lock.yaml`、`pnpm-workspace.yaml`、`cordis.patch.yml`、`cordis.yml`。这只是**配置文件**回退点，不等于完整回滚：不会自动卸载插件，也不包含 pnpm 依赖目录的内容。
4. 逐条 `& $DshCli plugin --profile <P> add <包名|包名@版本> [--registry ...]`；`$LASTEXITCODE -ne 0` 记入 `$failed` 并继续下一条。
5. 装完写版本快照（默认落在本次回退点目录里；`-NoSnapshot` 关闭，`-SnapshotPath` 改路径）：`profile`／`mode`／`registry`／`dshVersion`／`hostCompat`／`lockFile`／`locksTransitiveDependencies: false`／`generatedAt`／`packages[{ name, version, installed }]`。下次换机复现时把它交给 `-LockFile` 就是同一套版本。
6. 锁定模式装完逐条比对实际版本，不一致打 `version drift` 并 `exit 2`；有包安装失败 `exit 1`；末尾汇总并打印 next steps。

> 快照是「记录」，不是「可重建保证」：插件版本会下架、依赖会被上游重算，`-LockFile` 只是把漂移暴露出来，不保证装得上。

> `add` 一条会顺带重算整棵依赖，可能连带升级别的插件——所以**要么一次全量装完，要么先备份**。
>
> **现行已验证版本组**：[`../configs/install-snapshot.baseline.json`](../configs/install-snapshot.baseline.json) 记录 2026-12-22 在 DSH `0.3.0-rc.4` 上实收的 21 个精确版本（19 核心＋已装可选 `dsh-boot-suite@2.16.20`、`dsh-purge-community@1.8.21`，37 id）。本仓 `verify.ps1 -Profile desktop -TwinProfile -BootProbe` 对该已装集合实测 `RESULT: OK`；临时孪生 profile 复用真实 `node_modules`，不是全新安装。历史 2026-12-16 在独立 profile `0.3.0-rc.2` 上两阶段安装/BootProbe 的旧 21 组件已原文归档到 [`../configs/install-snapshot.baseline-2026-12-16.json`](../configs/install-snapshot.baseline-2026-12-16.json)（当时先默认 19 包含 copylee，再加 boot-suite／purge 成全量 21；按 v3.0.0 归类为 18 核心＋3 可选，未单独重跑纯核心 18 包）。现行与归档现行锁文件分别核对；“已验证”只指这一组宿主×插件版本，不是全新环境或所有版本组合的兼容承诺；锁只覆盖直接依赖。

## 可选件

可选件都不在核心 19 包里，条目记在 `plugins.json` 的 `optional[]`（带 `risk` 字段），索引见 [`../optional/README.md`](../optional/README.md)。

- **低风险 · `dsh-boot-suite`**（`risk: low`）：开机动画／聊天背景／启动模板；元数据与说明称不改宿主文件，但源码未审计。本机已装 `2.16.20` 且当前 rc.4 插件列表为 active；这不等于安全审计。安装走 [`../optional/boot-suite/install.ps1`](../optional/boot-suite/install.ps1)，无需接受风险开关。
- **低风险 · `@copylee/dsh-computer-use`**（`risk: low`，可选）：第三方桌面操控。宿主 0.3.0-rc.2 起已内置官方电脑操控插件，本插件不再是核心必需，仅按需安装，不要与官方插件在同一实例同时启用。不改宿主指令层与宿主文件，但桌面控制属于高权限能力（源码未审计）。安装走 [`../optional/computer-use/install.ps1`](../optional/computer-use/install.ps1)，无需接受风险开关。
- **有风险 · `dsh-purge-community`**（`risk: high`）：可改宿主指令层与宿主文件、不在 npm；本机已装 `1.8.21`，包声明支持 rc.4，可显式应用补丁并有备份回滚。安装不自动应用宿主补丁、不自动重启，也不意味着无需重验；风险与声明见 [`../optional/purge/README.md`](../optional/purge/README.md)。安装走 `../optional/purge/install.ps1 -IAcceptRisk`（不带只打印风险摘要并 exit 2）。

装了可选件之后跑验收：`-IncludeOptional` 全选（按 `optional[]` 条数加期望值），或 `-OptionalName dsh-boot-suite` 只算点名的那几个——装 purge 不必被迫连 boot-suite／computer-use 一起装。`-OptionalName` **覆盖** `-IncludeOptional`：两个都给时只算点名的；未知可选包名直接抛错退出。

## 验收

```powershell
# 桌面版：--dump-config 被应用独占，走孪生 profile
pwsh -NoProfile -File .\verify.ps1 -Profile desktop -TwinProfile `
  -DshCli 'C:\Program Files\DSH\resources\runtime\cli\bin\dsh.cmd'

# 普通 profile
pwsh -NoProfile -File .\verify.ps1 -Profile <P>
```

脚本末尾打印四行判定，只有 `overall : OK` 才算通过：

| 行 | 判据 |
| --- | --- |
| `install` | 按名核对：19 个核心包都在、无多余包；`-IncludeOptional` 时加上可选件的期望值（现行可选全装为 22），`-OptionalName` 时按点名加（覆盖 `-IncludeOptional`）。装了但没点名的可选件算「范围外」，只打一行 `note`，不判 FAIL。`dsh plugin list` 解析出 0 个包或空输出直接判 FAIL；给了 `-LockFile` 时还要求核心包版本一致，未入锁的可选件只打软警告 |
| `mount` | 31 个 `mountIds` 在 dump 里**各恰好 1 行**（`-IncludeOptional` 时再加 7 条）；`dsh plugin list` 无 `incompatible with` |
| `boot` | `-BootProbe` 时：状态必须 `ready`、日志里有 `dsh web: http`、`ready` 之后 3 秒进程仍存活、`dsh web: http` 能取到且 5 秒内返回、`did not activate` 为 0、`failed to import` 为 0、无法解析的 profile bundle 为 0；`ready` 却没实际观测到 HTTP 健康（含日志里没有 URL）判 FAIL，仅未传 `-BootProbe` 时才是 skipped |
| `overall` | 上面全 OK（未跑探针时不含 `boot`） |

**`boot` 是失败关闭的**：判定逻辑抽在 `lib/boot-probe.ps1` 的 `Get-BootProbeReport` 里，输入只有「状态」和「日志文本」，输出 `Passed`／`Problems`／`FailLines`。未知状态、空日志、超时、进程提前退出、日志里没有 `dsh web: http`、任何 `failed to import`、任何 `cannot resolve profile bundle`——一律算失败，不会因为「`did not activate` 是 0」就放过。探针实际运行后若 `ready` 但 HTTP 健康检查未得到 `ok`（日志没有 URL，或请求失败／超时），同样记失败；只有 `-BootProbe` 未启用时才把 `boot` 记成 skipped。没到 `ready` 时它会把日志最后几行以 `log tail:` 打出来；没激活的条目会把那行 `Error:` 原文打出来（否则只看到「1 条没激活」等于什么都没说）。超时由 `-BootTimeout`（默认 120 秒）控制。

**探针启动的是谁**：带 `-TwinProfile` 时启动孪生 profile（`<profile>-verify`），因为桌面版 profile 由 Electron 独占，CLI 直接启动会 `error: profile "desktop" is managed exclusively by the Electron application`——那不是插件问题，是宿主的所有权检查。孪生 profile 与真 profile 共用 `node_modules`（junction），所以 import 结果等价；它的插件数据目录是独立的，宿主会往那里写一次。

为什么需要它：`--dump-config` 只合成树、从不 `import` 插件，所以「id 在、依赖解析却崩了」的条目它看不出（实例：`dsh-better-sidebar` 在 0.2.3-alpha.4 上 import `@deepseek-ai/dsh-session/surface` 失败，dump 里仍是一行健康的 id）。探针会杀掉它自己起的进程，但会真的写一次插件数据目录。

两条设计约束：

- **认 id 不认 add 成功**：新版宿主有兼容门禁，`add` 成功仍可能在启动时被静默拒挂。
- **整行匹配**：`id: univer` 用宽匹配会把 `univer-viewer` 之类算进去，所以逐 id 用 `^\s*- id: <id>\s*$` 计数，必须 `== 1`。

孪生 profile（`-TwinProfile`）：建 `<profile>-verify`，复制 5 个配置文件，`node_modules` 用 **junction** 指回原 profile，dump 完用 `cmd /c rmdir` 拆链，拆完必须复核真 profile 的 `node_modules` 还在——拆不掉就立即抛错停下，**绝不 `Remove-Item -Recurse`**（会顺着链接删掉真 profile 的 `node_modules`）。

## plugins.json 字段

| 字段 | 含义 |
| --- | --- |
| `schemaVersion` | 结构版本，当前 `1` |
| `generatedAt` | 台账生成日 |
| `baseline` | 现行实测基线（2026-12-22，DSH 0.3.0-rc.4）：`dshVersion`／`host`／`shell`／`profile`／`measuredAt`；来自实际 `verify.ps1` 验收后更新，不随每次启动或清单编辑自动变化 |
| `counts` | `packages` 19、`mountIds` 31、`enabled` 29、`disabled` 2 |
| `versionPolicy` | 版本策略原文（不锁版本） |
| `packages[]` | 每项 `{ i, name, ids[], purpose, source, note?, permissions }`；`permissions` 见下 |
| `mountIds[]` | 31 个挂载 id 平铺，`verify.ps1` 直接读 |
| `optional[]` | 可选件（当前 3 个：`dsh-boot-suite` `risk: low`、`@copylee/dsh-computer-use` `risk: low`、`dsh-purge-community` `risk: high`），默认不参与校验，`-IncludeOptional`（全选）或 `-OptionalName`（逐个）才读 |
| `bundledNotToAdd[]` | 宿主自带 bundle，装了会打架 |
| `retired[]` | 已淘汰，只在历史里留名 |
| `permissionAudit` | 权限元数据的扫描方法、五类标签释义与限制说明。`method`：2026-12-15 对 0.2.2-rc.5 profile 已安装版本的静态源码扫描，2026-12-22 只单独静态扫描新增 `dsh-skydive@0.3.0`，其余升级版本未全部重扫；`installVerification` 独立记录 2026-12-22 在 0.3.0-rc.4 对现有 desktop 已装 21 包的 `-TwinProfile -BootProbe` 结果（37 id、启动存活通过），并明确它不是全新安装、不是运行期权限沙箱，也不是安全认证 |

`packages[].permissions = { fs[], net[], exec[], credentials[], modifiesHost, evidence }`：`fs` 取 `workspace`／`dsh-home`／`home`／`temp`／`none`，`net` 取 `outbound`／`loopback`／`none`，`exec` 取 `process-spawn`／`shell`／`none`，`credentials` 取 `host-llm`／`host-store`／`plugin-config`／`env`／`credential-files`／`none`，`modifiesHost` 为布尔。标签是静态扫描得到的直接调用面，**不是运行期沙箱结果**；经 shell、桌面控制工具、第三方依赖或原生代码获得的间接能力可能超出这些标签。

## 自检（不需要宿主）

```powershell
pwsh -NoProfile -File ..\tests\manifest.Tests.ps1      # 清单不变量 + 绝对路径／密钥扫描
pwsh -NoProfile -File ..\tests\boot-probe.Tests.ps1    # 探针判定矩阵（ready/timeout/exited/空日志/…）
```

改 `verify.ps1` 的判定规则必须同步 `boot-probe.Tests.ps1`；改 `plugins.json` 或 `install.ps1` 的包列表必须跑 `manifest.Tests.ps1`。`manifest.Tests.ps1` 还检查选择器／版本解析、权限字段与已验证基线、README 与 `插件名单.md` 的顺序一致性。CI（`.github/workflows/ci.yml`）跑这两套测试、全量语法、JSON 解析、EOL 检查与 tag／CHANGELOG 对应检查——**它不能替代真机 `-BootProbe`**。

## 维护

- **增删插件**：改 `plugins.json` 的 `packages` / `mountIds` / `counts`，**同时**改 `install.ps1` 里的包列表——包名目前是第二份硬编码，脚本不读 JSON；两份不一致就会出现「装的和验的不是一套」。新包还要补 `permissions` 与 `evidence`（并更新 `permissionAudit.method` 的扫描日期），跑 `manifest.Tests.ps1` 验证字段完整。
- **改完必跑** `verify.ps1`；`mountIds` 少写一个就等于少验一个。
- 宿主大版本升级后重跑一次：门禁判定会变，新宿主可能接受或拒绝不同的插件版本。

## 已知限制

- 仅 Windows；两个脚本用 PowerShell 7 语法（`pwsh`）。
- 桌面版的 CLI 必须是**与宿主同版本**的那一份；残留旧版本目录会产生假告警。
- `dsh plugin list` 报的版本可能比 `node_modules` 里的旧（实测 billion-context：list 0.1.218 / 目录 0.1.219）。锁文件按 `list` 的输出生成才不会假报 `version drift`；要确认真实版本看 `node_modules/<包>/package.json`。
- 第 9 条 `dsh-univer-office` 需要真 Chrome/Chromium；可选件 `dsh-purge-community` 不在 npm，见 `../optional/purge/`；`dsh-boot-suite` 在 npm，但要开机动画才装，见 `../optional/boot-suite/`；`@copylee/dsh-computer-use` 为第三方电脑操控可选件（0.3.0-rc.2 起官方已内置电脑操控，见 `../optional/computer-use/`）。
- `permissions` 多数来自 2026-12-15 的静态源码扫描，仅 `dsh-skydive@0.3.0` 是 2026-12-22 新做的静态扫描；未覆盖运行期动态行为，也不是安全审计。安装前的 5 文件备份只是配置回退点，不是完整回滚。

## 2026-12-22 的验证范围与证据

- **真实验收已完成**：2026-12-22 运行 `verify.ps1 -Profile desktop -TwinProfile -BootProbe -DshCli <0.3.0-rc.4 桌面 CLI 路径> -OptionalName @('dsh-boot-suite','dsh-purge-community')`，返回 `RESULT: OK`。manifest 21 包／37 id，可选点名生效；install listed 21／expected 21，missing／extra／drift 均 0；mount 检查通过；boot `ready`、存活、HTTP 通过，activation 0、import failures 0、unresolved bundles 0。共 6 条非阻断 patch 警告（5 条 redteam-*／1 条未安装 copylee）。
- **验收边界**：`-TwinProfile` 把真实 desktop 的 5 个配置文件复制到 `desktop-verify`，`node_modules` 以 junction 指向现有安装，随后在 `finally` 清理；本次没有重新运行安装器、没有做干净 profile 全新安装、没有逐项操作 GUI，也没有证明运行期权限受沙箱约束。它验证的是现有已装版本组在 rc.4 能通过本仓验收并真实启动，不能扩写为干净环境可复现或安全审计。
- **离线测试**：2026-12-22 本机实跑 `tests/manifest.Tests.ps1` 为 `RESULT: OK`；`tests/boot-probe.Tests.ps1` 为 `RESULT: OK (21 assertions)`。后者只验证探针判定矩阵，没有启动真实宿主；若 `pwsh` 被 PATH 中的 WindowsApps 别名遮蔽，自调用可能报无法在管道运行，应以可用的 PowerShell 7 路径重跑，不能把测试失败当作通过。