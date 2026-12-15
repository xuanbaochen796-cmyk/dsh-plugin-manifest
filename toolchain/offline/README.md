# offline — 断网安装包落点

`setup-toolchain.ps1` 先找这里的文件，找不到才联网。**实体文件不进版本库**（`.gitignore` 只放行本 README）。

## 需要哪些文件

| 文件名 | 来源 | 大约 |
| --- | --- | --- |
| `PowerShell-7.6.10-win-x64.msi` | `github.com/PowerShell/PowerShell/releases/download/v7.6.10/` | 110 MB |
| `python-3.13.3-amd64.exe` | `python.org/ftp/python/3.13.3/` | 27 MB |
| `pypdf-<ver>-py3-none-any.whl` | `pypi.org/project/pypdf/` | 330 KB |

## 怎么放进来

```powershell
# 有网机器，在本目录的上级执行：自动下载三件并写 SHA256SUMS.txt
pwsh -NoProfile -File ..\fetch-offline.ps1
```

也可以手动下载，按上表文件名丢进本目录——匹配用的是通配（`PowerShell-*-win-x64.msi`、`python-3*-amd64.exe`、`pypdf-*.whl`），版本号变了不用改脚本。

## 拷到断网机器

1. 整个 `offline\` 目录拷过去，保持目录名与层级（要和 `setup-toolchain.ps1` 同级）。
2. `pwsh -NoProfile -File ..\setup-toolchain.ps1 -Offline`
3. 可选校验：

```powershell
Get-Content .\SHA256SUMS.txt | ForEach-Object {
  $h, $n = $_ -split '\s+', 2
  if ((Get-FileHash -Algorithm SHA256 -LiteralPath $n).Hash.ToLower() -ne $h) { Write-Warning "mismatch: $n" }
}
```

## 注意

- 下载地址与版本号写死在 `fetch-offline.ps1` 的 `$targets` 与 `setup-toolchain.ps1` 顶部的 `$PwshUrl`；上游发新版就改那两处。
- 为什么 pwsh 用 7.6.10 而不是最新的 7.7.x：7.7.x 上游只发 `.zip` / `.msixbundle`，没有 `.msi`，静默安装走不通；7.6.10 是仍提供 `win-x64.msi` 的最新一版，满足 ≥ 7.0 的要求。
- Release 附件里**不放** pwsh 的 MSI（108 MB，本机网络拉取只有十几 KB/s，容易失败）；有网时用 `winget install --id Microsoft.PowerShell` 或 Microsoft Store，断网时自行把这个 MSI 拷进本目录。
- Python 包要选与目标机架构一致的（`amd64` / `arm64`）。
- `pypdf` 只需要一个 wheel；`fetch-offline.ps1` 用 `pip download --no-deps` 取当前最新。
- `SHA256SUMS.txt` 只能证明「拷过来没坏」：它是下载后在本机算的，和它自己对得上不代表来源可信；要防篡改得拿上游发布的哈希或签名来比。
- 这些文件体积大（约 137 MB），别提交进 git；跨机器转移用 U 盘／网盘。
