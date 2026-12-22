# optional/ — 可选件（默认都不装）

核心清单是 `plugin-manifest/` 里的 19 个包（2026-12-22 新增 `dsh-skydive`）。这里的东西**不进核心清单**：要么非必需，要么有代价。按代价分两类：低风险（不改宿主指令层与宿主文件；源码未审计）与高风险（会改宿主指令层与宿主文件）。

| 目录 | 风险 | 是什么 | 装它要接受的 |
| --- | --- | --- | --- |
| [`boot-suite/`](boot-suite/README.md) | **低** | `dsh-boot-suite`：开机动画、聊天背景、iframe 启动模板 | 只有观感变化；不改宿主文件，不碰指令层——但源码未审计，故记 `low` 而非 `none` |
| [`computer-use/`](computer-use/README.md) | **低** | `@copylee/dsh-computer-use`：第三方电脑操控工具面（键鼠／窗口／截图／剪贴板） | **非必需**：宿主 0.3.0-rc.2 起已内置官方电脑操控插件，本插件仅按需安装。不改宿主指令层与宿主文件，但桌面控制属于高权限能力（权限元数据见 `plugin-manifest/plugins.json`；源码未审计）；不要与官方电脑操控插件在同一实例同时启用 |
| [`purge/`](purge/README.md) | **有** | `dsh-purge-community`：提示词／规则清洗、演练台、unrestricted 预设 | 可改写宿主指令层／文件、不在 npm，风险独立把关；当前本机 `1.8.21` 已装且启用，适配 rc.4，但仍不等于其所有补丁已应用；风险见其 README |

## 怎么装

```powershell
# 低风险：直接装，无需风险开关
pwsh -NoProfile -File .\optional\boot-suite\install.ps1 -Profile desktop
pwsh -NoProfile -File .\optional\computer-use\install.ps1 -Profile desktop
# 有风险：必须先读风险，再显式接受
pwsh -NoProfile -File .\optional\purge\install.ps1 -Profile desktop -IAcceptRisk
```

## 装完怎么验

`plugin-manifest/verify.ps1` 按清单核核心 19 包／31 个挂载 id；2026-12-22 已对现有 desktop 已装集合真实运行 `-TwinProfile -BootProbe` 并点名下述两个可选件，21 包／37 id 通过（复用已装包，不是全新安装）。本机当前已装 `dsh-boot-suite@2.16.20` 与 `dsh-purge-community@1.8.21`，未装 `@copylee/dsh-computer-use`。装了哪个就加 `-OptionalName <包名>`，只把点名的那几个计入期望值（当前 3 条共 7 个 id）；`-IncludeOptional` 是「全选」，没装的也会算进去。

```powershell
pwsh -NoProfile -File .\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -DshCli <dsh.cmd> -OptionalName dsh-boot-suite
pwsh -NoProfile -File .\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -DshCli <dsh.cmd> -OptionalName '@copylee/dsh-computer-use'
```

## 台账在哪

`plugin-manifest/plugins.json` 的 `optional[]`：`name`、`ids`、`purpose`、`source`、`installer`、`riskDoc`、`risk`（`low`／`high`；`none` 留给将来真正零风险且审过源码的件）。要加新的可选件：先建条目 → 再建目录与脚本 → 最后在 `plugin-manifest/README.md` 与根 README 的可选件一节各加一行。文档／台账归类变化不会解除 purge 的 `risk: high` 和 `-IAcceptRisk`。
