# 贡献指南

本仓的目标不是「收录更多插件」，而是让一台机器的插件环境**可复现、可验收、可回退**。因此新增或修改都要能被下面这套流程复核。

## 1. 收录一个新插件

1. 在 Issue 里提供：包名、用途、上游仓库与文档、维护者、许可证、最近发布时间、是否需要额外权限或外部服务。
2. 完成来源与供应链核验：包名与仓库是否一致、是否同名仿冒、依赖是否固定、安装时是否下载额外内容。
3. 完成权限与行为审查：文件、网络、命令执行、凭据、数据上传、宿主配置修改、资源占用、自动化触发。
4. 在 [`docs/OPTIONAL_PLUGIN_SECURITY.md`](docs/OPTIONAL_PLUGIN_SECURITY.md) 写一条独立记录（文件名沿用历史，范围覆盖核心与可选件；字段见该文件表头），结论必须是「通过／有限通过／待核实／拒绝收录」之一，并写清证据与置信度。**新增第三方插件无论进入核心还是可选，均须先有这条记录；进入核心不是豁免。**没有实际审查证据就写待核实或限定范围，不补写「通过」。
5. 改 `plugin-manifest/plugins.json`：`packages[]` 增条目、`mountIds[]` 增 id、`counts` 同步；若是可选件，进 `optional[]` 并给 `risk`，**不要**进 `mountIds[]`。
6. 同步 `plugin-manifest/install.ps1` 的 `$pkgs` 列表、`插件名单.md`、根 `README.md` 的插件总表。
7. 跑 `tests/manifest.Tests.ps1` 与 `tests/boot-probe.Tests.ps1`，都必须 `RESULT: OK`。
8. 在真机上跑 `verify.ps1 -TwinProfile -BootProbe`，把输出贴进 PR。
9. 更新 `CHANGELOG.md`。

只凭推荐、下载量或星标数不接受收录；宣传文案不能代替证据。

## 2. 修改已有条目

- 只改文档：直接提 PR。
- 改版本范围、默认启停、包名、上游地址：等同新增，需要重新审查并在安全记录里追加一次复审（保留旧结论与日期，不要覆盖）。
- 降级或移除插件：说明原因（漏洞、上游停维护、许可变化、宿主不兼容），并在 `CHANGELOG.md` 记为兼容性变更。

## 3. 改脚本

脚本的硬规则（也写在根 `README.md` 第二部分）：

- 备份在破坏性操作**之前**；失败要留下可读原因，不要静默吞掉退出码。
- 外部命令必须检查退出码；失败路径不得写成成功。
- 验收脚本对「探针没起来／日志读不到／状态未知」必须失败关闭（`plugin-manifest/lib/boot-probe.ps1`）。
- 不锁定版本是默认策略；需要固定时用 `-LockFile`，不要把版本硬编码进脚本。
- 锁文件必须覆盖全部核心包：缺项／多项／空版本／重复项一律中止，不许回退 latest（`lib/lock.ps1`）；改核心清单时同步 `lib/host-compat.ps1` 的已验证宿主表。
- 不新增管理员权限要求；不把网络内容直接执行。

## 4. 本地自检（提交前）

```powershell
pwsh -NoProfile -File tests/boot-probe.Tests.ps1
pwsh -NoProfile -File tests/manifest.Tests.ps1
# 语法：逐文件解析，全部应为 OK
Get-ChildItem -Recurse -Filter *.ps1 | ForEach-Object {
  $e = $null; $t = $null
  [void][System.Management.Automation.Language.Parser]::ParseFile($_.FullName, [ref]$t, [ref]$e)
  if ($e.Count) { "ERR $($_.Name): $($e[0].Message)" } else { "OK  $($_.Name)" }
}
```

## 5. 提交与发布

- 提交信息用中文，一行说清改了什么（例：`feat(verify): 启动探针失败关闭`）。
- 推送、打 tag、建 Release 由维护者执行；外部 PR 合并后由维护者统一发布。
- 未经维护者授权，不创建 Release、不改远端分支、不下架他人内容。

## 6. 版本号与发布

版本号遵循语义化版本 `vMAJOR.MINOR.PATCH`，tag 用 annotated tag，与 `CHANGELOG.md` 的版本节一一对应。不发明第四段，不用日期版本。

| 级别 | 触发条件（满足任一） | 本仓例子 |
|---|---|---|
| **MAJOR** | 按旧文档操作会得到不同结果；或脚本参数不再兼容；或 `plugins.json` 顶层结构变化 | v2.0.0：`install.ps1` 去掉 `-PurgeTarball`、可选件移出核心（默认装 21 → 19）、新增顶层 `optional[]` |
| **MINOR** | 向后兼容的新增：新开关、新可选件、新测试或 CI、成体系的文档新增；**判定加严**（原先通过现在会失败） | `-BootProbe`、`-LockFile`、`-IncludeOptional`、`optional/boot-suite/` |
| **PATCH** | 只修错字、过期数字、措辞、链接，或修 bug 但不改用法与判定口径 | `37 → 32` 之类过期计数、排版 |

两条硬规则：

1. 只要 `verify.ps1` 的判定结果可能由 OK 变 FAIL（不增删参数），至少 MINOR。
2. 只要按旧文档操作结果不同（装的包变少、命令报参数错），就是 MAJOR。

预发布：只有「写好但未在真机跑通」才用 `vX.Y.Z-rc.N`。必须三者齐备才允许打无后缀 tag：两套测试 `RESULT: OK`、真机 `verify.ps1 -TwinProfile -BootProbe` 为 `RESULT: OK`、CI 绿。

发布七步（缺一步不发）：

1. `tests/manifest.Tests.ps1`、`tests/boot-probe.Tests.ps1` 均 `RESULT: OK`。
2. 真机 `verify.ps1 -TwinProfile -BootProbe`（装可选件再加 `-IncludeOptional`）→ `RESULT: OK`。
3. `CHANGELOG.md` 把 `## Unreleased` 改为 `## vX.Y.Z — YYYY-MM-DD`，标题下一行写 `tested-with: DSH <版本>`。
4. 根 `README.md`「维护者 → 最近更新」与 CHANGELOG 文档表同步版本号。
5. 提交 `chore(release): vX.Y.Z`。
6. `git tag -a vX.Y.Z -m "vX.Y.Z: 一句话主题"` → `git push origin main --tags` → 镜像 `git push --mirror <DR/git-dr/…git>`。
7. `gh release create vX.Y.Z --title "vX.Y.Z — 一句话主题" --notes-from-tag`；不挂二进制资产（`toolchain/offline/*` 不入库也不上传）。

冻结规则：**已 push 的 tag 不许移动、重建、删除**。发错就打新 PATCH，并在 `CHANGELOG.md` 写「vX.Y.Z 作废，见 vX.Y.(Z+1)」。唯一例外：tag 未 push 且仓未公开。

宿主兼容性用元数据表达，不与宿主版本号对齐：`CHANGELOG.md` 每节必写 `tested-with: DSH <版本>`（可多值），根 README「基线」行同步；宿主版本不编进 tag 名。
## 7. 不接受

- 把可选件改成默认安装、或用一次总确认代替逐项确认；
- 为了通过检查而放宽检查、删除失败用例、伪造测试输出；
- 提交凭据、个人数据、真实运行日志、绝对用户路径；
- 无法说明来源与许可证的插件。
