# optional/boot-suite — 开机动画（低风险可选件）

`dsh-boot-suite`：桌面 App 启动时的两幕动画（暖白／鲸鱼娘扫描睁眼）、可换聊天背景与循环视频、内置 iframe 启动模板「全景大肥鱼-含彩蛋版」。

> 当前运行记录（2026-12-22）：本机已安装 `2.16.20` 并启用；同日真实 `verify.ps1 -Profile desktop -TwinProfile -BootProbe` 点名包含本可选件，现有 desktop 已装集合 21 包／37 id 启动验收通过（`RESULT: OK`，孪生复用已装包，不是全新安装）。这是加载验证，不是本仓对 `2.16.20` 的源码审计，旧安全记录仍为元数据级有限通过，见 [`../../docs/OPTIONAL_PLUGIN_SECURITY.md`](../../docs/OPTIONAL_PLUGIN_SECURITY.md)。

- 挂载 id：`dsh-boot-suite`（1 条）
- 上游：npm；`github.com/LeeRolling/dsh-boot-suite`
- 作用面：**只在桌面 App 窗口显示**；不改宿主指令层、不改宿主文件、不写 registry。不装就是没有开机动画，别的功能一个不少。

## 为什么不在核心清单

不是因为有风险，是因为**非必需**：纯观感件。核心清单只收「不装就没法工作」的东西。

## 风险说明

- **装**：向 `package.json` 加一条依赖（插件自带 default 配置），回退点由脚本自动做。
- **跑**：只加载本地动画资源，不联网、不上传。
- **卸**：`dsh plugin --profile <P> remove dsh-boot-suite`；导入的素材留在插件目录，要腾空间自己删。
- **升级宿主**：`engines.dsh` 没写死范围（只要求 node >= 20），一般不用重装；真出问题 remove 掉即可。
- **不会发生的事**：不改宿主文件、不注入提示词、不接管工具调用——这是它和 [`../purge/`](../purge/README.md) 的根本区别。

## 装 / 卸

```powershell
pwsh -NoProfile -File .\optional\boot-suite\install.ps1 -Profile desktop -DshCli '<path to dsh.cmd>'
pwsh -NoProfile -File .\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -DshCli '<path to dsh.cmd>' -OptionalName dsh-boot-suite
& '<path to dsh.cmd>' plugin --profile desktop remove dsh-boot-suite
```

参数与核心安装脚本一致：`-Profile`（默认 `desktop`）、`-DshCli`、`-Registry`（默认 `https://registry.npmmirror.com/`）、`-BackupRoot`。
