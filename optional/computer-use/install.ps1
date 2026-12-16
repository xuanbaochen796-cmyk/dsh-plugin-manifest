# install.ps1 - install the optional @copylee/dsh-computer-use (third-party desktop control add-on)
# it is NOT part of the core set (../plugin-manifest/install.ps1)
# DSH 0.3.0-rc.2 already includes the official computer-use plugin. Install this only if you need the third-party plugin; do not enable both in the same instance.
# usage: pwsh -NoProfile -File install.ps1 -Profile desktop -DshCli '<path to dsh.cmd>'
param(
  [string]$Profile = 'desktop',
  [string]$DshCli = '',
  [string]$Registry = 'https://registry.npmmirror.com/',
  [string]$BackupRoot = ''
)

$ErrorActionPreference = 'Stop'

function Resolve-DshCli([string]$explicit) {
  if ($explicit) {
    if (-not (Test-Path -LiteralPath $explicit)) { throw "dsh CLI not found: $explicit" }
    return (Resolve-Path -LiteralPath $explicit).Path
  }
  $c = Get-Command dsh -ErrorAction SilentlyContinue
  if ($c) { return $c.Source }
  foreach ($base in @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA)) {
    if (-not $base -or -not (Test-Path -LiteralPath $base)) { continue }
    $hit = Get-ChildItem -LiteralPath $base -Recurse -Filter dsh.cmd -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($hit) { return $hit.FullName }
  }
  throw 'dsh CLI not found. Pass -DshCli <full path to dsh.cmd>.'
}

$dsh = Resolve-DshCli $DshCli
$dshHome = if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $env:USERPROFILE '.dsh' }
$profDir = Join-Path (Join-Path $dshHome 'profiles') $Profile
if (-not (Test-Path -LiteralPath $profDir)) { throw "profile directory not found: $profDir" }
Write-Host "dsh CLI : $dsh"
Write-Host "profile : $Profile  ($profDir)"

# --- 1. rollback point --------------------------------------------------------
$ts = Get-Date -Format 'yyyyMMdd-HHmmss'
$bk = if ($BackupRoot) { Join-Path $BackupRoot ("backup-computer-use-$Profile-$ts") } else { Join-Path (Join-Path $dshHome 'profiles') (".backup-computer-use-$Profile-$ts") }
New-Item -ItemType Directory -Path $bk -Force | Out-Null
foreach ($n in @('package.json', 'pnpm-lock.yaml', 'pnpm-workspace.yaml', 'cordis.patch.yml', 'cordis.yml')) {
  $src = Join-Path $profDir $n
  if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination (Join-Path $bk $n) -Force }
}
Write-Host "backup  : $bk"

# --- 2. install ---------------------------------------------------------------
$regArg = @()
if ($Registry) { $regArg = @("--registry=$Registry") }
Write-Host 'installing @copylee/dsh-computer-use ...'
& $dsh plugin --profile $Profile add '@copylee/dsh-computer-use' @regArg
if ($LASTEXITCODE -ne 0) {
  Write-Warning "install FAILED (exit $LASTEXITCODE) - rollback point: $bk"
  exit 1
}

# --- 3. summary ---------------------------------------------------------------
Write-Host ''
Write-Host 'done: @copylee/dsh-computer-use'
Write-Host 'next steps'
Write-Host '  1. restart the desktop app after install'
Write-Host '  2. official computer-use is already built in on DSH 0.3.0-rc.2; do not enable both in the same instance'
Write-Host "  3. verify: ..\..\plugin-manifest\verify.ps1 -Profile <P> -DshCli <dsh.cmd> -OptionalName '@copylee/dsh-computer-use'"
Write-Host '  4. remove: dsh plugin --profile <P> remove @copylee/dsh-computer-use'
