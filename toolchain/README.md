# toolchain — 外部依赖（pwsh 7 / Python / pypdf）

这里只管三件**不是插件**的东西：跑 `plugin-manifest/` 两个脚本、以及 Univer／PDF 类插件所依赖的外部运行时。

## 三件依赖

| 组件 | 版本要求 | 谁在用 | 基线实测 |
| --- | --- | --- | --- |
| PowerShell 7（`pwsh`） | ≥ 7.0 | `install.ps1`、`verify.ps1` 全是 pwsh 语法，5.1 跑不动 | 7.7.1（Store 版，2026-12-16 复核） |
| Python | ≥ 3.10 | PDF 相关脚本；`pypdf` 的宿主 | 3.13.3 |
| pypdf | ≥ 5.0 | 读／写 PDF（打印 PDF、合页、抽文本） | 6.19.0 |

## 三条命令

```powershell
# 1. 查：只读，缺什么报什么，末行 RESULT: OK / FAIL
pwsh -NoProfile -File .\check-toolchain.ps1

# 2. 装：只补缺的那几件；先找 .\offline\ 里的安装包，没有才联网下
pwsh -NoProfile -File .\setup-toolchain.ps1

# 3. 断网机器：先在有网机器上把安装包抓进 .\offline\，整目录拷过去
pwsh -NoProfile -File .\fetch-offline.ps1
pwsh -NoProfile -File .\setup-toolchain.ps1 -Offline
```

## 查找顺序（写死在 `setup-toolchain.ps1` 里）

1. 显式参数：`-PwshMsi` / `-PythonSetup` / `-PythonExe`；
2. `offline\` 下按通配匹配（`PowerShell-*-win-x64.msi`、`python-3*-amd64.exe`、`pypdf-*.whl`）；
3. 官方 URL 下载（缓存到 `%TEMP%\dsh-toolchain`）。

加 `-Offline` 时第 3 步改成直接报错——不会在你以为断网可用的时候偷偷联网。

## 离线兜底

`offline/` 是安装包落点，实体文件不进版本库（`.gitignore` 只放行其中的 `README.md`）。包名、来源、校验方式见 [`offline/README.md`](offline/README.md)。

## 边界

- 不装 DSH、不改 profile、不写注册表；只补上面三件运行时。
- 安装动作都是静默的（`msiexec /qn`、Python `/quiet`）；装完要**开新终端**新 PATH 才生效。
- msiexec 报 1603／1625 是权限问题：用管理员终端重跑同一条命令。
- 本目录的脚本只被 `plugin-manifest/` 和人工使用，不被任何插件加载。
