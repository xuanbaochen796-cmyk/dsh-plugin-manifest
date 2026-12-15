<#
.SYNOPSIS
  Download the three installers into .\offline\ so a machine without internet can still set up.
.DESCRIPTION
  Writes PowerShell-<ver>-win-x64.msi, python-<ver>-amd64.exe and a pypdf wheel into
  .\offline\, then a SHA256SUMS.txt so the transfer can be verified on the offline host.
  Copy the whole offline\ folder across; run setup-toolchain.ps1 -Offline there.
.EXAMPLE
  pwsh -NoProfile -File .\fetch-offline.ps1
.EXAMPLE
  pwsh -NoProfile -File .\fetch-offline.ps1 -SkipPwsh -SkipPython
#>
[CmdletBinding()]
param(
  [switch]$SkipPwsh,
  [switch]$SkipPython,
  [switch]$SkipPypdf
)

$ErrorActionPreference = 'Stop'
$dir = Join-Path $PSScriptRoot 'offline'
New-Item -ItemType Directory -Path $dir -Force | Out-Null

$targets = @()
# NOTE: 7.7.x ships no .msi upstream (zip / .msixbundle only) - 7.6.10 is the newest release that still ships a win-x64 MSI.
if (-not $SkipPwsh)   { $targets += [pscustomobject]@{ name = 'PowerShell-7.6.10-win-x64.msi'; url = 'https://github.com/PowerShell/PowerShell/releases/download/v7.6.10/PowerShell-7.6.10-win-x64.msi' } }
if (-not $SkipPython) { $targets += [pscustomobject]@{ name = 'python-3.13.3-amd64.exe';      url = 'https://www.python.org/ftp/python/3.13.3/python-3.13.3-amd64.exe' } }

foreach ($t in $targets) {
  $dest = Join-Path $dir $t.name
  if (Test-Path -LiteralPath $dest) { Write-Host "skip (exists): $($t.name)"; continue }
  Write-Host "download: $($t.url)"
  Invoke-WebRequest -Uri $t.url -OutFile $dest -UseBasicParsing
  $mb = (Get-Item -LiteralPath $dest).Length / 1MB
  Write-Host ("  -> {0}  {1:N1} MB" -f $dest, $mb)
}

if (-not $SkipPypdf) {
  $py = (Get-Command python -ErrorAction SilentlyContinue).Source
  if (-not $py) { Write-Warning 'python not found - skipped the pypdf wheel' }
  else {
    Write-Host 'download: pypdf wheel (via pip)'
    & $py -m pip download pypdf --only-binary :all: --no-deps --dest $dir
  }
}

$lines = Get-ChildItem -LiteralPath $dir -File |
         Where-Object { $_.Name -ne 'SHA256SUMS.txt' } |
         ForEach-Object {
           $h = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLower()
           '{0}  {1}' -f $h, $_.Name
         }
if ($lines) { $lines | Set-Content -LiteralPath (Join-Path $dir 'SHA256SUMS.txt') -Encoding utf8 }

Write-Host ''
Write-Host "offline dir: $dir"
Write-Host 'copy this folder next to setup-toolchain.ps1 on the offline machine, then:'
Write-Host '  pwsh -NoProfile -File .\setup-toolchain.ps1 -Offline'
