# DSH 0.2.3-alpha.4 兼容性实测记录

> 实测时间：2026-12-06 21:30–22:10（Asia/Shanghai）。测试机：Windows 11 22631，pwsh 7.7.0，profile 名 `0.2.3-alpha.4`。
> 本记录为一次性快照：作者随后删除了该宿主版本，本文只作为历史证据保留，不代表现行基线。

## 结论速览

| 项 | 结果 |
| --- | --- |
| 核心 20 包能否装上 | **20/20 装上**，其中 19 个装即通过，`dsh-ops` 需一次手工豁免 |
| 挂载 id | 32 条，各 1 行，`ids off-spec : 0` |
| 门禁冲突 | `incompatible : 0`（豁免后） |
| 运行时激活 | **1 个 entry 未激活**：`dsh-better-sidebar` import 失败 |
| 网页端 | 可用；首屏「需要访问许可」是 `dsh-boot-suite` 的开机动画第 4 幕，右上角 `SKIP` 可跳过 |

## 1 · dsh-ops 被引擎门禁拦下

安装时报：

```
Plugin dsh-ops@0.5.7 is incompatible with dsh 0.2.3-alpha.4:
  requirements {"engines.dsh": ">=0.2.2-rc.1 <0.2.3-0 || 0.2.3-alpha.2"}
```

`dsh-ops` 声明支持到 `0.2.3-alpha.2`，没有 `0.2.3-alpha.3` 之后的区间；npm 上 latest 仍是 0.5.7，0.5.1–0.5.5 的区间更窄，换版本无用。

处置（宿主自带的口子）：

```powershell
dsh plugin --profile 0.2.3-alpha.4 allow-version dsh-ops@0.5.7 --dsh-version 0.2.3-alpha.4 --accept-risk
```

成功回显 `allowed dsh-ops@0.5.7 for DSH 0.2.3-alpha.4`，再装即通过。实测 dsh-ops 在这个版本上读写、grep 正常。

## 2 · dsh-better-sidebar 无法 import（真 bug，非安装问题）

启动日志：

```
dsh: warning: 1 entry did not activate
better-sidebar (dsh-better-sidebar): failed to import: Error [ERR_PACKAGE_PATH_NOT_EXPORTED]:
  Package subpath './surface' is not defined by "exports" in
  ...\node_modules\@deepseek-ai\dsh-session\package.json
  imported from ...\profiles\0.2.3-alpha.4\node_modules\dsh-better-sidebar\lib\index.js
```

根因：宿主把 `@deepseek-ai/dsh-session` 的 `exports` 收窄成 `.`、`./types`、`./src/*`、`./package.json`，包内已无 `surface` 文件；而插件第 16 行仍写着

```js
import { foldSurface, isSurfaceEligibleType } from "@deepseek-ai/dsh-session/surface";
```

已试版本：`0.33.0`（`engines.dsh: >=0.2.2-rc.3 <0.3.0`）与 `0.34.0-alpha.3`（2026-12-04，`>=0.2.3-alpha.3`，当时 latest），同一条 import，同样失败 ⇒ 上游尚未适配，不是装漏。

影响：其余 entry 正常，侧边栏功能缺失，每次启动多一行 warning。处置见 [`troubleshooting.md`](troubleshooting.md) 的「0.2.3-alpha.4 起 better-sidebar 加载失败」。

## 3 · 为什么原来的验收看不见这个失败

`verify.ps1` 原本三条判据都基于 `dsh --dump-config`，而它只合成配置树、不 `import` 任何插件，stderr 为空。于是「id 挂上了、代码起不来」这类失败它一律看不见。

本次为此加了可选开关 `-BootProbe`：真启动一次 profile（`--host 127.0.0.1 --port 0 --no-open`），数启动报告里的 `did not activate` 与 `failed to import`，命中就把原文打出来，判据加一条 `activation : 0`。同一 profile 上的对照结果：

```
不加 -BootProbe ：RESULT: OK
加   -BootProbe ：activation : 1  (expected 0) → RESULT: FAIL
```

## 4 · 其它观察

- **首屏「需要访问许可 / ACCESS PERMISSION REQUIRED / 等待用户授权」不是错误页**。它是 `dsh-boot-suite` 的开机动画（自述「五步交互式访问授权」），右上角 `SKIP` 一点就进主界面；主界面里工作区列表、插件、插件市场、自动化任务、上下文洞察、免费搜索、记忆系统、cost-meter、余额挂件都正常。
- **`--dump-config` 是标志，不是子命令**。写 `dsh --profile P dump-config` 会报 `error: too many arguments. Expected 0 arguments but got 1`；正确写法是 `dsh --profile P --dump-config`。
- **`install.ps1` 的备份目录落在 profiles 根下**，不在 profile 内：`~/.dsh/profiles/.backup-0.2.3-alpha.4-20261206-215136/`（`cordis.yml`、`cordis.patch.yml`、`package.json`、`pnpm-workspace.yaml` 4 件）。清理旧版本时别忘了这里。
- **多版本实例的实际安装位置**由启动器决定，不在 `启动器的安装目录\`。本次实例在 `%USERPROFILE%\.dsh-win\versions\0.2.3-alpha.4\`，CLI 是同目录的 `dsh.cmd`。

## 5 · 要复现的话

```powershell
# 1. 装（19 个直接过，dsh-ops 会被拦）
pwsh -NoProfile -File .\plugin-manifest\install.ps1 -Profile 0.2.3-alpha.4 -DshCli <dsh.cmd>
# 2. 豁免 dsh-ops 后补装
dsh plugin --profile 0.2.3-alpha.4 allow-version dsh-ops@0.5.7 --dsh-version 0.2.3-alpha.4 --accept-risk
pwsh -NoProfile -File .\plugin-manifest\install.ps1 -Profile 0.2.3-alpha.4 -DshCli <dsh.cmd>
# 3. 验收（-BootProbe 才会看见 better-sidebar 的失败）
pwsh -NoProfile -File .\plugin-manifest\verify.ps1 -Profile 0.2.3-alpha.4 -DshCli <dsh.cmd> -BootProbe
```

## 6 · 与基线 0.2.2-rc.5 的差异

| 项 | 0.2.2-rc.5（现行基线） | 0.2.3-alpha.4 |
| --- | --- | --- |
| `dsh-ops` 门禁 | 直接通过 | 需 `allow-version` 豁免，否则装不上 |
| `dsh-better-sidebar` | 正常 | import 失败（`./surface` 导出被移除） |
| 首屏 | 无授权动画 | boot-suite 五步动画，需 `SKIP` |
| 其余 18 包 | 正常 | 正常 |

结论：0.2.3-alpha.4 可以作为尝鲜版本用，但 `dsh-better-sidebar` 缺失、`dsh-ops` 需豁免，不具备替代 `0.2.2-rc.5` 的条件。