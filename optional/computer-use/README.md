# optional/computer-use — 第三方电脑操控（可选件）

> 当前状态（2026-12-22）：本机 desktop profile 未安装本可选件。下面保留其能力说明、历史安装方式与静态审查范围；当前运行的是宿主内置官方 CUA，不要把此可选件配置当作已启用。

`@copylee/dsh-computer-use`（挂载 id `copylee-computer-use`，1 条）：第三方 Windows 桌面操控工具面（`computer`／`computer_batch`／`windows`／`ui_elements`／`show_user`／`clipboard` 等），支持按 App 授权、截图／点击／输入／滚轮、圈画示范与宏等。

- 上游：npm；`github.com/copylee711/dsh-computer-use`（Windows x64，需 Electron 桌面宿主）
- 能力与权限（2026-12-15 静态扫描）：可读写工作区、`DSH_HOME`、用户目录与临时目录；本地回环 IPC；启动子进程；不直接保存凭据；不改宿主配置。键盘／剪贴板／窗口控制可以接触敏感内容，控制范围以你的授权为准。

## 为什么改为可选件

宿主自 `0.3.0-rc.2` 起已内置官方电脑操控插件（`@deepseek-ai/dsh-cua` 等，Windows 下配套 `dsh-cua-windows`）。本第三方插件不再是核心必需；需要它特有的按 App 授权／圈画／宏等扩展时再按需安装。

**不要与官方电脑操控插件在同一实例同时启用**：两套工具面和桌面输入通道可能争用同一块桌面。日常优先用官方 CUA，确需此插件时再单独启用。

## 风险与限制

- 桌面操控是高权限能力：能读取屏幕、剪贴板与窗口内容，并模拟键鼠；不要把密码输入交给它，密码和验证码用 `show_user` 交回本人；只对可信 App 授权。
- 源码未逐行审计，运行时行为尚未在本仓做安全审计；上面权限标签来自 2026-12-15 静态扫描，不是运行期沙箱结论。分发／升级后应复核。
- 与宿主版本耦合；若 `verify.ps1` 或启动出现 `incompatible with`／`activation` 失败，先停用或卸载它。
- 配置快照里如果保留了 `- id: copylee-computer-use`，但当前 profile 没有安装本插件，宿主会报 `patch: entry "copylee-computer-use" not found`。不用它就删除那条配置，或安装本插件后再用。

## 装 / 验 / 卸

```powershell
pwsh -NoProfile -File .\optional\computer-use\install.ps1 -Profile desktop -DshCli '<path to dsh.cmd>'
pwsh -NoProfile -File .\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -DshCli '<path to dsh.cmd>' -OptionalName '@copylee/dsh-computer-use'
& '<path to dsh.cmd>' plugin --profile desktop remove '@copylee/dsh-computer-use'
```

参数：`-Profile`（默认 `desktop`）、`-DshCli`、`-Registry`（默认 `https://registry.npmmirror.com/`）、`-BackupRoot`。脚本会和核心安装脚本一样先备份 5 个配置文件到 `.backup-computer-use-<profile>-<时间戳>`；这只是配置回退点，不会自动卸载插件或回滚依赖目录。

## 安全审查

见 `../../docs/OPTIONAL_PLUGIN_SECURITY.md` 中 `@copylee/dsh-computer-use` 一节。
