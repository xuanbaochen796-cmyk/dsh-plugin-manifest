# optional/ — 可选件（默认都不装）

核心清单是 `plugin-manifest/` 里的 19 个包。这里的东西**不进核心清单**：要么非必需，要么有代价。按代价分两类：

| 目录 | 风险 | 是什么 | 装它要接受的 |
| --- | --- | --- | --- |
| [`boot-suite/`](boot-suite/README.md) | **低** | `dsh-boot-suite`：开机动画、聊天背景、iframe 启动模板 | 只有观感变化；不改宿主文件，不碰指令层——但源码未审计，故记 `low` 而非 `none` |
| [`purge/`](purge/README.md) | **有** | `dsh-purge-community`：提示词／规则清洗、演练台、unrestricted 预设 | 会改宿主指令层与宿主文件、不在 npm、升级后要重装；法律与安装风险见其 README |

## 怎么装

```powershell
# 低风险：直接装，无需风险开关
pwsh -NoProfile -File .\optional\boot-suite\install.ps1 -Profile desktop
# 有风险：必须先读风险，再显式接受
pwsh -NoProfile -File .\optional\purge\install.ps1 -Profile desktop -IAcceptRisk
```

## 装完怎么验

`plugin-manifest/verify.ps1` 默认只核核心 19 包 / 31 个挂载 id。装了哪个就加 `-OptionalName <包名>`，只把点名的那几个计入期望值（当前 2 条共 6 个 id）；`-IncludeOptional` 是「全选」，没装的也会算进去。

```powershell
pwsh -NoProfile -File .\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -DshCli <dsh.cmd> -OptionalName dsh-boot-suite
```

## 台账在哪

`plugin-manifest/plugins.json` 的 `optional[]`：`name`、`ids`、`purpose`、`source`、`installer`、`riskDoc`、`risk`（`low`／`high`；`none` 留给将来真正零风险且审过源码的件）。要加新的可选件：先建条目 → 再建目录与脚本 → 最后在 `plugin-manifest/README.md` 与根 README 的可选件一节各加一行。
