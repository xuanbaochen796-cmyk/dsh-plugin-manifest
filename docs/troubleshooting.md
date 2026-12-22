# 故障排查

先记住一句话：**装得上 ≠ 挂得上**。新版宿主有兼容门禁，`add` 成功也可能在启动时被静默拒挂。判断挂没挂，永远以 `--dump-config` 里的整行 `- id: <id>` 为准，不看 add 的返回码。

## 常见现象

| 现象 | 原因 | 处置 |
| --- | --- | --- |
| `add` 成功，但工具／面板不出现 | 被门禁拦下，或客户端插件未热挂载 | 先重启宿主，再跑 `plugin-manifest/verify.ps1` 核对 id；仍不行说明被门禁拒绝（换更旧版本，或见「强制豁免」） |
| `incompatible with <宿主版本>` | 包声明不支持当前宿主 | 多数情况换更旧版本即可；确要强上见「强制豁免」 |
| 启动告警 `patch: entry "…" not found` | 插件补丁想改的官方组件该宿主没有，补丁被忽略 | 已知无害，不影响挂载；判挂没挂仍以 `- id:` 为准 |
| 设置区报「…设置区尚未注册」 | 市场热挂载的临时 id | 重启宿主 |
| `univer_screenshot` / `univer_print_pdf` 报 `Code: 0` | 缺真 Chrome/Chromium | 见下节 |
| `EPERM … rename pnpm-lock.yaml.<数字>` | 宿主占用锁文件 | 原样重跑那一条命令 |
| `[WARN] Issues with peer dependencies found` | pnpm 的 peer 提示 | 可忽略 |
| `ERR_PNPM_GIT_DEP_PREPARE_NOT_ALLOWED` | 装了 git 依赖但未允许构建 | 按报错给出的**精确 resolution** 写进 `<P>\pnpm-workspace.yaml` 的 `allowBuilds`（裸包名或 `*` 无效） |
| 桌面版 `--profile` 报 `managed exclusively by the Electron application` | 参数位置不对 | `--profile` 要写在子命令**之后** |
| `verify.ps1` 报某 id 计到 0 行 | 真没挂，或 id 拼错 | 打开 dump 搜 `- id:`，逐字比对 `plugins.json` 的 `mountIds` |

## 第 9 条：真 Chrome 前置

症状：`UNIVER_RENDER_RENDER_FAILED: Failed to launch the browser process: Code: 0`。插件只在自己固定的缓存目录找浏览器，目录为空时回退 Edge，而 Edge 在无头上下文里以 0 退出。

```powershell
# A. 让插件下载它期望的 Chrome 到自己的缓存目录（走国内镜像）
$env:PUPPETEER_DOWNLOAD_BASE_URL = 'https://cdn.npmmirror.com/binaries/chrome-for-testing'
npx @puppeteer/browsers install chrome@<报错里给出的 buildId> --path "$env:USERPROFILE\.cache\univer-cli-sdk\browsers"

# B. 机器上已有 Chrome/Chromium：直接指过去
$env:UNIVER_RENDER_BROWSER = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
```

装完应有 `%USERPROFILE%\.cache\univer-cli-sdk\browsers\chrome\win64-<buildId>\chrome-win64\chrome.exe`；不用改 DSH 配置、不用重启。

## 强制豁免（确要装被门禁拦下的版本）

```powershell
& $DshCli plugin --profile <P> allow-version <包名>@<版本> --dsh-version <当前宿主版本> --accept-risk
& $DshCli plugin --profile <P> version-exemptions                                       # 查看已有豁免
& $DshCli plugin --profile <P> revoke-version <包名>@<版本> --dsh-version <当前宿主版本>   # 撤销
```

豁免是**逐精确版本**的（包版本 × 宿主版本）。客户端 API 是否真兼容未知，出现白屏等异常就撤销。

## 换宿主版本之后要重做的四件事

1. 重跑 `verify.ps1`（门禁判定会变）。
2. 逐个确认设置页还在：`prompt-enhance`、「状态文案」、免费搜索 provider、`cost-meter`、`dsh-univer-office`。
3. 重确认 Chrome 仍可用，必要时重设 `UNIVER_RENDER_BROWSER`。
4. 重确认状态文案面板与插件市场入口可用（这两条最依赖宿主客户端 API）。

## 卸载后的残留

卸载只动 `package.json` / `pnpm-lock.yaml` / `node_modules`，**不会**清插件自己的数据目录，例如：

- `%DSH_HOME%\storages\<插件>\`
- `%DSH_HOME%\status-rotator\config.json`
- `%DSH_HOME%\.dshw-*.json` 与 `whale-audio` / `whale-roles` / `whale-bubble-imgs` 目录

不再用就手工删，删前用 `(Get-Item <路径>).FullName` 对一下路径。

## `boot : FAIL` 但插件全都在（宿主配置漂移；旧记录当时为 18 个）

**现象**：`verify.ps1 -TwinProfile -BootProbe` 打印 `boot : state ready, activation 1 … -> FAIL`，警告行类似：

```text
llm-deepseek-account (@deepseek-ai/dsh-llm-deepseek-account): Error: llm-deepseek-account:
models is no longer configurable; the account /models listing supplies the catalog.
Remove models from this entry and adjust single models with modelOverrides.<model id>
```

**原因**：不是第三方插件，是宿主自带条目 `llm-deepseek-account` 的配置过期——`cordis.yml` 里还留着 `models` 键，新版宿主已经不再接受（模型目录改由账号 `/models` 提供）。`mount` 行照样全绿，因为 `--dump-config` 不 import。

**处置**：从该 profile 的 `cordis.yml` 里删掉 `models` 键（要按模型微调就改用 `modelOverrides.<model id>`），再跑一次探针。这是宿主配置漂移，**不要**去改 `plugins.json` 或卸载插件。

同类情况：任何 `skipping profile bundle … cannot resolve profile bundle` 也算 `boot` 失败——那是依赖没装进 profile（`node_modules` 缺包），不是 import 崩。

## 0.2.3-alpha.4 起 better-sidebar 加载失败

现象：宿主启动日志出现

```
dsh: warning: 1 entry did not activate
better-sidebar (dsh-better-sidebar): failed to import: Error [ERR_PACKAGE_PATH_NOT_EXPORTED]:
Package subpath './surface' is not defined by "exports" in ...\@deepseek-ai\dsh-session\package.json
```

原因：0.2.3-alpha.4 把 `@deepseek-ai/dsh-session` 的导出收窄成 `"."`、`"./types"`、`"./src/*"`、`"./package.json"`，`./surface` 连文件都不存在了；而 `dsh-better-sidebar` 的 `lib/index.js` 仍然 `import { foldSurface, isSurfaceEligibleType } from "@deepseek-ai/dsh-session/surface"`。

已试：`0.33.0`（engine `<0.3.0`）与 `0.34.0-alpha.3`（engine `>=0.2.3-alpha.3`）都是同一条 import，均失败，说明是上游未适配，不是装漏。

处置：等上游出新版；暂时 `dsh plugin --profile <P> remove dsh-better-sidebar`，或留着不管（其余 entry 正常，`verify.ps1 -BootProbe` 会如实报 `activation : 1`）。

整轮 0.2.3-alpha.4 的实测细节（含 `dsh-ops` 门禁豁免、首屏授权动画、备份目录位置）见 [`compat-0.2.3-alpha.4.md`](compat-0.2.3-alpha.4.md)。

## DSH 0.3.0-rc.3：dsh-ops 不兼容与 schemastery 版本偏低（2026-12-16 实测，已回退 rc.2）

现象：升级到 0.3.0-rc.3 后，`dsh-ops` 被判定为不兼容（`incompatible with ...`）；profile 里 `@deepseek-ai/schemastery` 实际为 `3.18.5`，低于 `dsh-better-sidebar@0.35.1` 的 `>=3.20.0 <4`、`dsh-univer-office@0.8.0` 与 `dsh-rewind-plugin@0.28.0` 的 `^3.20.0`。

原因：`dsh-ops@0.5.8` 的 `engines.dsh` 只列到 `0.3.0-rc.2`（`0.3.0-alpha.1 || 0.3.0-rc.1 || 0.3.0-rc.2`），不包含 rc.3；同时旧依赖把 profile 的 `@deepseek-ai/schemastery` hoist 到 3.18.5，而 rc.3 自带 3.20.1，profile 本地旧版优先加载。

处置：先回退 DSH `0.3.0-rc.2`，等 dsh-ops 与其他上游明确适配 rc.3 后再升级；`host-compat.ps1` 已把 `0.3.0-rc.3` 记为 `incompatible`，默认拒绝安装，不要用 `-AllowIncompatibleHost` 硬升。仅把 schemastery 对齐到 3.20.1 不能解决 dsh-ops 的 engines 门禁。版本矩阵见 [`compat.md`](compat.md)。

**后续（2026-12-22）**：本机运行态为 DSH `0.3.0-rc.4`，`dsh-ops@0.5.11`、`dsh-purge-community@1.8.21` 等已装；随后已用本仓 `verify.ps1 -Profile desktop -TwinProfile -BootProbe` 对现有已装集合完成真实验收（21 包／37 id，`RESULT: OK`），范围见下一节。上面是 rc.3 当时实测记录，不是对 rc.4 的当前告警。

## DSH 0.3.0-rc.4：当前维护注意（2026-12-22）

- **真实验收已做，边界是“已装集合”**：2026-12-22 后续运行 `verify.ps1 -Profile desktop -TwinProfile -BootProbe -DshCli <桌面 rc.4 CLI> -OptionalName @('dsh-boot-suite','dsh-purge-community')`，返回 `RESULT: OK`：21 包／37 id，missing／extra／drift 0，mount 检查通过，boot `ready` 且稳定存活、HTTP 正常，activation 0、import failures 0、unresolved bundles 0。脚本把真实 profile 的 5 个配置复制到临时 `desktop-verify`，`node_modules` 用 junction 复用现有安装并在 `finally` 清理；**不是全新安装、不是干净环境重跑、不是 GUI 逐项点验，也不是权限沙箱**。`host-compat.ps1` 与现行基线已同步，历史 rc.2 基线另档保留。
- **`/compact` 没出现或调用失败**：`billion-context@0.1.219` 接管压缩的 lane 会停用原生自动压缩与宿主 `command-compact`，这是设计行为。只在 profile 把 `command-compact` 设 `disabled: false` 不足以恢复，wire guard 仍会拒；不要只关 `bili-compaction-gate`（会让预设永久 pending）。要原生压缩应移除整个 `billion-context` bundle（会改 profile 的 bundle 清单，先备份并明确这是卸载动作）；不需要取回原生压缩就保留现状。
- **`dsh-ops`**：旧版 `0.5.8` 在 rc.3/rc.4 不兼容的故障，由升级到 `0.5.11` 后缓解；当前安装为跨平台版本，Windows 下 Bash/PowerShell 是可选的集成。若仍见旧版 `incompatible with`，先确认当前 profile 实际加载版本，不要直接加 `-AllowIncompatibleHost`。
- **`dsh-purge-community`**：本机从旧 `1.8.1` 升到 `1.8.21` 后仍为 active。安装包声明兼容 rc.4，安装不自动改宿主 `app.asar`、不自动重启；若用户显式选择应用面板补丁，才走其备份与后续重启提示。不要把“已安装并 active”误判成“宿主补丁已自动应用”，也不要因新版本适配 rc.4 就绕过高风险确认。
- **新增 `dsh-skydive`**：核心第 19 条实际挂载名是 `cua-flow`，不要在 dump 中找 `skydive` 或 `dsh-skydive`。它调用官方 CUA 与当前模型路由；缺官方 CUA、模型不可用或未满足动作审批时会按工具报错处理，不是 `dsh-ops` 的旧式工具。