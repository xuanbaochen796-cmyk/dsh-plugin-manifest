<#
.SYNOPSIS
  Check the three external dependencies: PowerShell 7 (pwsh), Python 3.10+, pypdf.
.DESCRIPTION
  Read-only. Prints one row per component and ends with RESULT: OK (exit 0) or
  RESULT: FAIL (exit 1). Nothing is installed here - see setup-toolchain.ps1.
.EXAMPLE
  pwsh -NoProfile -File .\check-toolchain.ps1
.EXAMPLE
  pwsh -NoProfile -File .\check-toolchain.ps1 -PythonExe C:\Python313\python.exe
#>
[CmdletBinding()]
param(
  [string]$PythonExe = ''
)

$ErrorActionPreference = 'Stop'

$MinPwsh  = [version]'7.0'
$MinPy    = [version]'3.10'
$MinPypdf = [version]'5.0.0'

function Test-Pwsh {
  $r = [ordered]@{ exe = ''; version = ''; ok = $false }
  if ($PSVersionTable.PSVersion.Major -ge 7) {
    try { $r.exe = (Get-Process -Id $PID).Path } catch { $r.exe = (Get-Command pwsh -ErrorAction SilentlyContinue).Source }
    $r.version = $PSVersionTable.PSVersion.ToString()
  } else {
    $c = Get-Command pwsh -ErrorAction SilentlyContinue
    if ($c) {
      $r.exe = $c.Source
      try { $r.version = ((& $c.Source -NoProfile -Command '$PSVersionTable.PSVersion.ToString()') -join '').Trim() } catch { $r.version = '' }
    }
  }
  if ($r.version) { $r.ok = ([version]$r.version -ge $MinPwsh) }
  return [pscustomobject]$r
}

function Get-PythonProbes {
  if ($PythonExe) { return @(, @($PythonExe)) }
  $probes = @()
  foreach ($n in @('python', 'python3')) {
    $c = Get-Command $n -ErrorAction SilentlyContinue
    if ($c) { $probes += , @($c.Source) }
  }
  $c = Get-Command py -ErrorAction SilentlyContinue
  if ($c) { $probes += , @($c.Source, '-3') }
  foreach ($p in @(
      'C:\Program Files\Python313\python.exe',
      'C:\Program Files\Python312\python.exe',
      (Join-Path $env:LOCALAPPDATA 'Programs\Python\Python313\python.exe'),
      (Join-Path $env:LOCALAPPDATA 'Programs\Python\Python312\python.exe'))) {
    if (Test-Path -LiteralPath $p) { $probes += , @($p) }
  }
  return $probes
}

function Invoke-Py([string[]]$probe, [string]$code) {
  $exe = $probe[0]
  $rest = @()
  if ($probe.Count -gt 1) { $rest = $probe[1..($probe.Count - 1)] }
  # 2>$null keeps probe noise from candidates that do not exist
  return (& $exe @rest -c $code 2>$null)
}

function Test-Python {
  # probe every candidate, do not stop at the first that answers: an old
  # interpreter earlier on PATH (3.8) would otherwise hide a good one (3.13)
  # and report a failure that a later probe would have passed
  $best = $null
  foreach ($probe in Get-PythonProbes) {
    $ver = (Invoke-Py $probe "import sys;print('%d.%d.%d' % sys.version_info[:3])") -join ''
    if (-not $ver) { continue }
    $ver = $ver.Trim()
    $pdf = (Invoke-Py $probe 'import pypdf;print(pypdf.__version__)') -join ''
    if ($pdf) { $pdf = $pdf.Trim() } else { $pdf = '' }
    $info = [pscustomobject]@{
      exe = ($probe -join ' ')
      version = $ver
      ok = ([version]$ver -ge $MinPy)
      pypdf = $pdf
      pypdfOk = ($pdf -and ([version]$pdf -ge $MinPypdf))
    }
    if ($info.ok -and $info.pypdfOk) { return $info }
    if ($null -eq $best) { $best = $info }
    elseif ([version]$info.version -gt [version]$best.version) { $best = $info }
  }
  if ($null -ne $best) { return $best }
  return [pscustomobject]@{ exe = ''; version = ''; ok = $false; pypdf = ''; pypdfOk = $false }
}

$pwshInfo = Test-Pwsh
$pyInfo   = Test-Python

$rows = @(
  [pscustomobject]@{ component = 'pwsh';   need = ">= $MinPwsh";  found = $(if ($pwshInfo.version) { $pwshInfo.version } else { 'not found' });  ok = $pwshInfo.ok;  where = $pwshInfo.exe }
  [pscustomobject]@{ component = 'python'; need = ">= $MinPy";    found = $(if ($pyInfo.version) { $pyInfo.version } else { 'not found' });      ok = $pyInfo.ok;    where = $pyInfo.exe }
  [pscustomobject]@{ component = 'pypdf';  need = ">= $MinPypdf"; found = $(if ($pyInfo.pypdf) { $pyInfo.pypdf } else { 'not found' });        ok = $pyInfo.pypdfOk; where = '' }
)

$rows | Format-Table -AutoSize component, need, found, ok, where | Out-String -Width 200 | Write-Host

# accepted band vs the line these scripts were actually exercised on: still
# OK, but say so instead of pretending every accepted version is equivalent
$soft = @()
if ($pwshInfo.ok -and ([version]$pwshInfo.version -lt [version]'7.4')) { $soft += 'pwsh < 7.4' }
if ($pyInfo.ok -and ([version]$pyInfo.version -lt [version]'3.11')) { $soft += 'python < 3.11' }
if ($pyInfo.pypdfOk -and ([version]$pyInfo.pypdf -lt [version]'7.0.0')) { $soft += 'pypdf < 7.0.0' }
if ($soft.Count) { Write-Warning ('accepted but below the tested line: ' + ($soft -join ', ')) }

$bad = @($rows | Where-Object { -not $_.ok })
if ($bad.Count -eq 0) {
  Write-Host 'RESULT: OK'
  exit 0
}
Write-Warning ('missing or too old: ' + (($bad | ForEach-Object { $_.component }) -join ', '))
Write-Host 'next: pwsh -NoProfile -File .\setup-toolchain.ps1   (add -Offline to use .\offline\)'
Write-Host 'RESULT: FAIL'
exit 1
