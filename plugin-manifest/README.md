# plugin-manifest

插件清单的**事实层 + 执行层 + 验证层**：一份 JSON 台账，两个 PowerShell 脚本。

- `install.ps1` 按台账逐条安装；`verify.ps1` 按台账逐条核对——**装完之后到底挂没挂上，只认后者**。
- 不改宿主文件、不写注册表、不动 `cordis.yml`；插件设置值一律留空由各插件默认。

## 文件

| 文件 | 角色 | 说明 |
| --- | --- | --- |
| `plugins.json` | 事实层 | 20 个包 → 挂载 id → 用途 → 上游；附 32 个挂载 id 平铺清单、1 个可选件（`optional[]`）、7 个宿主自带 bundle（不要装）、4 个已淘汰插件 |
| `install.ps1` | 执行层 | 逐条 `dsh plugin add`，**只写包名不锁版本**；装前做回退点；单条失败不中断 |
| `verify.ps1` | 验证层 | 读 `plugins.json`，用 `--dump-config` 对 32 个挂载 id 逐个**精确计数**（`-IncludeOptional` 时连可选件一起核）；桌面版用孪生 profile 绕开 `--dump-config` 独占；`-BootProbe` 额外真启动一次核 `did not activate` |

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

脚本行为：

1. 先做回退点 `backup-<profile>-<yyyyMMdd-HHmmss>`，复制 `package.json`、`pnpm-lock.yaml`、`pnpm-workspace.yaml`、`cordis.patch.yml`、`cordis.yml`。
2. 逐条 `& $DshCli plugin --profile <P> add <包名> [--registry ...]`；`$LASTEXITCODE -ne 0` 记入 `$failed` 并继续下一条。
3. 末尾汇总成功／失败、打印 4 条 next steps；有失败则 `exit 1`。

> `add` 一条会顺带重算整棵依赖，可能连带升级别的插件——所以**要么一次全量装完，要么先备份**。

## 可选件

`dsh-purge-community` 不在核心 20 包里。它改宿主指令层与宿主文件、不在 npm、宿主升级后要重装，法律与安装风险、声明见 [`../optional/purge/README.md`](../optional/purge/README.md)。安装走 `../optional/purge/install.ps1 -IAcceptRisk`（不带这个开关只打印风险摘要并 exit 2）。装了它之后跑验收要加 `-IncludeOptional`。

## 验收

```powershell
# 桌面版：--dump-config 被应用独占，走孪生 profile
pwsh -NoProfile -File .\verify.ps1 -Profile desktop -TwinProfile `
  -DshCli 'C:\Program Files\DSH\resources\runtime\cli\bin\dsh.cmd'

# 普通 profile
pwsh -NoProfile -File .\verify.ps1 -Profile <P>
```

**三条同时为真才算通过**（脚本末尾打印 `RESULT: OK`；加 `-BootProbe` 时多一条）：

1. `plugins.json` 的 32 个 `mountIds` 在 dump 里**各恰好 1 行**（`-IncludeOptional` 时再加上可选件的 5 条）；
2. `dsh plugin list` 全程没有 `incompatible with`；
3. `packages listed : 20`（`-IncludeOptional` 时 21）。

`-BootProbe` 追加第 4 条：真启动一次 profile（`--host 127.0.0.1 --port 0 --no-open`），启动报告里 `did not activate` 计数为 0，超时由 `-BootTimeout`（默认 120 秒）控制。

为什么需要它：`--dump-config` 只合成树、从不 `import` 插件，所以「id 在、依赖解析却崩了」的条目它看不出（实例：`dsh-better-sidebar` 在 0.2.3-alpha.4 上 import `@deepseek-ai/dsh-session/surface` 失败，dump 里仍是一行健康的 id）。探针会杀掉它自己起的进程，但会真的写一次插件数据目录。

两条设计约束：

- **认 id 不认 add 成功**：新版宿主有兼容门禁，`add` 成功仍可能在启动时被静默拒挂。
- **整行匹配**：`id: univer` 用宽匹配会把 `univer-viewer` 之类算进去，所以逐 id 用 `^\s*- id: <id>\s*$` 计数，必须 `== 1`。

孪生 profile（`-TwinProfile`）：建 `<profile>-verify`，复制 5 个配置文件，`node_modules` 用 **junction** 指回原 profile，dump 完用 `cmd /c rmdir` 拆链。**禁止对它跑 `Remove-Item -Recurse`**（会顺着链接删掉真 profile 的 `node_modules`）。

## plugins.json 字段

| 字段 | 含义 |
| --- | --- |
| `schemaVersion` | 结构版本，当前 `1` |
| `generatedAt` | 台账生成日 |
| `baseline` | 实测基线：`dshVersion`／`host`／`shell`／`profile`／`measuredAt` |
| `counts` | `packages` 20、`mountIds` 32、`enabled` 30、`disabled` 2 |
| `versionPolicy` | 版本策略原文（不锁版本） |
| `packages[]` | 每项 `{ i, name, ids[], purpose, source, note? }` |
| `mountIds[]` | 32 个挂载 id 平铺，`verify.ps1` 直接读 |
| `optional[]` | 可选件（当前 1 个：`dsh-purge-community`），默认不参与校验，`-IncludeOptional` 才读 |
| `bundledNotToAdd[]` | 宿主自带 bundle，装了会打架 |
| `retired[]` | 已淘汰，只在历史里留名 |

## 维护

- **增删插件**：改 `plugins.json` 的 `packages` / `mountIds` / `counts`，**同时**改 `install.ps1` 里的包列表——包名目前是第二份硬编码，脚本不读 JSON；两份不一致就会出现「装的和验的不是一套」。
- **改完必跑** `verify.ps1`；`mountIds` 少写一个就等于少验一个。
- 宿主大版本升级后重跑一次：门禁判定会变，新宿主可能接受或拒绝不同的插件版本。

## 已知限制

- 仅 Windows；两个脚本用 PowerShell 7 语法（`pwsh`）。
- 桌面版的 CLI 必须是**与宿主同版本**的那一份；残留旧版本目录会产生假告警。
- 第 9 条 `dsh-univer-office` 需要真 Chrome/Chromium；可选件 `dsh-purge-community` 不在 npm，见 `../optional/purge/`。