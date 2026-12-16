# dsh-purge-community — 可选件（默认不装）

本目录**不在**核心插件清单里。核心清单是 18 个包，见 [`../../plugin-manifest/plugins.json`](../../plugin-manifest/plugins.json)。

这里只有一件东西：`dsh-purge-community`。它需要显式 `-IAcceptRisk` 才会安装，装之前请把第 3、4 节读完。

## 1. 它是什么

提示词／规则清洗与演练台。挂载 5 个 id：`dsh-purge`、`dsh-purge-redteam`、`dsh-purge-presets`、`dsh-purge-redteam-store`、`dsh-purge-redteam-ui`。

功能面：改写宿主指令层文本、注入 shim、写 override 文件，并提供不受限 agent 预设与红队预设集。

## 2. 为什么单独拎出来

- 它改的不是界面，是**指令层与审批／沙箱语义**，影响所有会话（含定时任务、子代理）。
- 它不在 npm（`dsh-purge` 这个名字只是 `0.0.0-stage` 占位），只能从 GitHub Release tarball 或 `github:` 装，版本不可由 registry 约束。
- 安装时会**修改宿主自身文件**；宿主升级后必须重跑安装，卸载也可能留 wrapper 与 `.bak`。
- 核心清单不该让 18 个正常插件的「装完即用」为一个治理类插件承担额外风险。

## 3. 安装风险（技术）

1. **改写宿主指令层**：清洗会替换／注入提示词片段，对所有会话生效，包括自动化与子代理；想恢复只能靠安装前备份。
2. **引擎级语义改变**：它的绕过／审批语义与宿主自身权限模型叠加。出现「命令没有被按预期拦截」时，很难判断是它还是宿主。
3. **宿主升级即失效**：宿主每次升级（本仓当前基线 0.3.0-rc.2），注入点可能移位，需重跑安装并重新 `verify.ps1 -IncludeOptional`；在 0.3.0-rc.2 启动时会出现 5 条非阻断的旧 `redteam-*` patch entry warning，5 个 `dsh-purge` 挂载 id 均已加载，BootProbe 通过。
4. **卸载残留**：实测卸载后宿主 `resources` 目录仍可能留 wrapper 与 `.bak`；本仓 2026-12-03 记录过一次手工清理（`log/2026-12/12-03.md`）。
5. **版本漂移**：GitHub tarball 无 registry 版本约束，重装可能拿到不同代码；建议锁到具体 release tag 并留档。
6. **排查干扰**：它会改变「插件被禁用」的判定，排查插件冲突时应先摘掉它。

## 4. 法律与合规风险（自行评估）

> 以下是常见风险清单，不是法律意见。是否可用，由使用者与所在组织的法务／安全负责人判断。

1. **软件许可**：修改第三方软件（宿主）的文件与运行语义，可能违反其最终用户许可协议／服务条款；本仓不为任何一方作出授权。
2. **网络安全与数据**：在未获授权的系统上用它绕过访问控制、审计或计费，可能触犯《网络安全法》《数据安全法》《刑法》第 285／286 条等；用它处理他人数据须有合法性基础（《个人信息保护法》）。
3. **单位内部合规**：企业／机构环境修改 agent 行为，可能违反内部安全基线、等保或审计要求；上线前应走变更审批。
4. **行业监管**：金融、医疗、教育等行业对自动化决策与记录留存另有规定。
5. **责任归属**：用它产出的内容、执行的命令，责任在使用者，不在插件作者或本仓维护者。
6. **用途限制**：不得用于规避付费／授权控制，不得用于攻击非授权目标，不得违反服务条款。

## 5. 声明与免责

- 本仓只做**技术记录与个人实验**的整理，不提供任何授权、担保或合规背书。
- 插件由第三方维护（`github.com/kingcharleslzy-ai/dsh-purge`），作者与版权归其所有者；本仓不镜像其代码，只放安装说明。
- 使用本目录任何内容造成的损失（数据、账号、合规、法律后果），本仓作者与贡献者不承担责任。
- 所在国家／地区或组织规定禁止此类修改时，不应安装。
- 不认同以上任一条，请不要执行 `install.ps1`。

## 6. 真要装的话

三个前提：① 安装前有完整回退点（profile 备份＋宿主文件副本）；② 只在个人或沙箱机器上；③ 装完立刻 verify。

```powershell
# 默认源：GitHub 上的仓库分支包
pwsh -NoProfile -File .\install.ps1 -IAcceptRisk

# 或锁到具体 release tarball
pwsh -NoProfile -File .\install.ps1 -IAcceptRisk -PurgeTarball 'https://github.com/kingcharleslzy-ai/dsh-purge/releases/download/vX.Y.Z/dsh-purge-community-X.Y.Z.tgz'
```

不带 `-IAcceptRisk` 时脚本只打印风险摘要并退出（exit 2），不改任何文件。

装完验证（`-OptionalName` 只把本件计入期望值，不必连带其他可选件）：

```powershell
pwsh -NoProfile -File ..\..\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -OptionalName dsh-purge-community
```

## 7. 卸载

```powershell
& "<dsh.cmd 路径>" plugin --profile desktop remove dsh-purge-community
```

卸载后检查宿主 `resources` 目录是否残留 wrapper 或 `.bak`，以及 `%USERPROFILE%\.dsh` 下的 override 文件；有残留按 [`../../docs/troubleshooting.md`](../../docs/troubleshooting.md) 处理。

## 文件

| 文件 | 用途 |
| --- | --- |
| `README.md` | 本文：风险、声明、安装与卸载 |
| `install.ps1` | 独立安装脚本，必须带 `-IAcceptRisk` |
