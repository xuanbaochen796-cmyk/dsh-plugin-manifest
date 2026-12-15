<#
.SYNOPSIS
  Install whatever check-toolchain.ps1 reports missing: PowerShell 7, Python, pypdf.
.DESCRIPTION
  Per component: explicit parameter, then a local installer in .\offline\, then the
  official URL. -Offline forbids the download step instead of failing silently to DNS.
  All installs are silent. After installing pwsh or Python, open a NEW terminal so PATH
  is refreshed before the next check.
.EXAMPLE
  pwsh -NoProfile -File .\setup-toolchain.ps1
.EXAMPLE
  pwsh -NoProfile -File .\setup-toolchain.ps1 -Offline
#>
[CmdletBinding()]
param(
  [switch]$Offline,
  [string]$Mirror = 'https://pypi.tuna.tsinghua.edu.cn/simple',
  [string]$PwshMsi = '',
  [string]$PythonSetup = '',
  [string]$PythonExe = ''
)

$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$offlineDir = Join-Path $here 'offline'
$cache = Join-Path ([System.IO.Path]::GetTempPath()) 'dsh-toolchain'

# 7.7.x 上游只发 zip / .msixbundle，没有 .msi；7.6.10 是仍提供 win-x64.msi 的最新一版。
$PwshUrl   = 'https://github.com/PowerShell/PowerShell/releases/download/v7.6.10/PowerShell-7.6.10-win-x64.msi'
$PythonUrl = 'https://www.python.org/ftp/python/3.13.3/python-3.13.3-amd64.exe'

function Write-Step([string]$title) { Write-Host ''; Write-Host "== $title" }

function Find-Offline([string]$pattern) {
  if (-not (Test-Path -LiteralPath $offlineDir)) { return '' }
  $hit = Get-ChildItem -LiteralPath $offlineDir -Filter $pattern -File -ErrorAction SilentlyContinue |
         Sort-Object Name -Descending | Select-Object -First 1
  if ($hit) { return $hit.FullName }
  return ''
}

function Get-Or-Download([string]$explicit, [string]$pattern, [string]$url) {
  if ($explicit) {
    if (-not (Test-Path -LiteralPath $explicit)) { throw "not found: $explicit" }
    return (Resolve-Path -LiteralPath $explicit).Path
  }
  $local = Find-Offline $pattern
  if ($local) { Write-Host "local   : $local"; return $local }
  if ($Offline) { throw "offline mode: no file matching $pattern under $offlineDir" }
  New-Item -ItemType Directory -Path $cache -Force | Out-Null
  $dest = Join-Path $cache ([System.IO.Path]::GetFileName(([uri]$url).AbsolutePath))
  if (-not (Test-Path -LiteralPath $dest)) {
    Write-Host "download: $url"
    Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing
  }
  Write-Host "cached  : $dest"
  return $dest
}

function Invoke-Check {
  $exe = 'powershell.exe'
  if ($PSVersionTable.PSVersion.Major -ge 7) {
    try { $exe = (Get-Process -Id $PID).Path } catch { $exe = 'pwsh' }
  }
  & $exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $here 'check-toolchain.ps1') -PythonExe $PythonExe | Out-Host
  return $LASTEXITCODE
}

Write-Step 'current state'
$code = Invoke-Check
if ($code -eq 0) { Write-Host ''; Write-Host 'nothing to install.'; exit 0 }

# --- 1. PowerShell 7 ---------------------------------------------------------
# presence is not enough: PowerShell 6 answers Get-Command but fails the 7.0 gate
$pwshCmd = Get-Command pwsh -ErrorAction SilentlyContinue
$pwshVer = ''
if ($pwshCmd) { try { $pwshVer = ((& $pwshCmd.Source -NoProfile -Command '$PSVersionTable.PSVersion.ToString()') -join '').Trim() } catch { $pwshVer = '' } }
if (-not ($pwshVer -and ([version]$pwshVer -ge [version]'7.0'))) {
  Write-Step 'PowerShell 7'
  $msi = Get-Or-Download $PwshMsi 'PowerShell-*-win-x64.msi' $PwshUrl
  $msiArgs = '/i "' + $msi + '" /qn /norestart ADD_PATH=1'
  Write-Host "msiexec $msiArgs"
  $p = Start-Process -FilePath 'msiexec.exe' -ArgumentList $msiArgs -Wait -PassThru
  if ($p.ExitCode -eq 3010) { Write-Host 'installed (a reboot is suggested)' }
  elseif ($p.ExitCode -ne 0) { Write-Warning "msiexec exit $($p.ExitCode) - rerun this script in an elevated terminal" }
  else { Write-Host 'installed. open a NEW terminal before the next check.' }
}

# --- 2. Python ---------------------------------------------------------------
# same shape: a 3.8 on PATH must not stop the 3.10 installer
$pyCmd = Get-Command python -ErrorAction SilentlyContinue
$pyVer = ''
if ($pyCmd) { try { $pyVer = ((& $pyCmd.Source -c "import sys;print('%d.%d.%d' % sys.version_info[:3])") -join '').Trim() } catch { $pyVer = '' } }
if (-not ($pyVer -and ([version]$pyVer -ge [version]'3.10'))) {
  Write-Step 'Python'
  $setupExe = Get-Or-Download $PythonSetup 'python-3*-amd64.exe' $PythonUrl
  Write-Host "installer: $setupExe"
  $p = Start-Process -FilePath $setupExe -ArgumentList @('/quiet', 'InstallAllUsers=0', 'PrependPath=1', 'Include_pip=1', 'Include_test=0') -Wait -PassThru
  if ($p.ExitCode -ne 0) { Write-Warning "python installer exit $($p.ExitCode)" }
  else { Write-Host 'installed. open a NEW terminal before the next check.' }
}

# --- 3. pypdf ----------------------------------------------------------------
Write-Step 'pypdf'
if ($PythonExe) { $py = $PythonExe }
else {
  $c = Get-Command python -ErrorAction SilentlyContinue
  if ($c) { $py = $c.Source } else { $py = '' }
}
if (-not $py) {
  Write-Warning 'python is not on PATH in this process - open a NEW terminal and rerun this script'
} else {
  # an installed-but-old pypdf used to print 'already present' and never upgrade
  $pdfVer = (& $py -c 'import pypdf;print(pypdf.__version__)' 2>$null) -join ''
  if ($pdfVer) { $pdfVer = $pdfVer.Trim() }
  if (-not ($pdfVer -and ([version]$pdfVer -ge [version]'5.0.0'))) {
    $wheel = Find-Offline 'pypdf-*.whl'
    if ($wheel -or $Offline) {
      Write-Host "pip install --no-index --find-links $offlineDir pypdf"
      & $py -m pip install --no-index --find-links $offlineDir pypdf
    } else {
      Write-Host "pip install --upgrade pypdf  (index: $Mirror)"
      & $py -m pip install --upgrade --index-url $Mirror pypdf
    }
  } else { Write-Host ('already present: pypdf ' + $pdfVer) }
}

# --- 4. final state ----------------------------------------------------------
Write-Step 'final check'
$code = Invoke-Check
if ($code -eq 0) { Write-Host ''; Write-Host 'RESULT: OK'; exit 0 }
Write-Host ''
Write-Host 'RESULT: FAIL - if pwsh or Python was just installed, open a NEW terminal and rerun check-toolchain.ps1'
exit 1
