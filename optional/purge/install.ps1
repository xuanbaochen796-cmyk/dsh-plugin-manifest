# install.ps1 - OPTIONAL: install dsh-purge-community (prompt-layer cleaner / red-team bench)
#
# The core set is 19 packages and does NOT include this one. Read README.md in this
# folder before running. Without -IAcceptRisk this script prints the risk summary and
# exits 2, touching nothing.
#
# usage: pwsh -NoProfile -File .\install.ps1 -IAcceptRisk [-PurgeTarball <release .tgz url>]
param(
  [string]$Profile = 'desktop',
  [string]$DshCli = '',
  [string]$Registry = 'https://registry.npmmirror.com/',
  [string]$Source = 'github:kingcharleslzy-ai/dsh-purge',
  [string]$PurgeTarball = '',
  [string]$BackupRoot = '',
  [switch]$IAcceptRisk
)

$ErrorActionPreference = 'Stop'

if (-not $IAcceptRisk) {
  Write-Host ''
  Write-Host 'dsh-purge-community is OPTIONAL and OFF by default.'
  Write-Host 'If enabled to patch the host, it can rewrite its prompt layer and install shims/overrides.'
  Write-Host 'This installer only backs up profile config and runs plugin add; it does not apply host patches.'
  Write-Host 'Legal and compliance risk (host licence terms, unauthorized-access law, org policy)'
  Write-Host 'is yours to assess. See the README in this folder.'
  Write-Host ''
  Write-Host 'rerun with -IAcceptRisk if you still want it:'
  Write-Host '  pwsh -NoProfile -File .\install.ps1 -IAcceptRisk'
  exit 2
}

function Resolve-DshCli([string]$explicit) {
  if ($explicit) {
    if (-not (Test-Path -LiteralPath $explicit)) { throw "dsh CLI not found: $explicit" }
    return (Resolve-Path -LiteralPath $explicit).Path
  }
  $c = Get-Command dsh -ErrorAction SilentlyContinue
  if ($c) { return $c.Source }
  foreach ($base in @($env:ProgramFiles, $env:LOCALAPPDATA)) {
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
$bk = if ($BackupRoot) { Join-Path $BackupRoot $('purge-' + $Profile + '-' + $ts) } else { Join-Path (Join-Path $dshHome 'profiles') ('.backup-purge-' + $Profile + '-' + $ts) }
New-Item -ItemType Directory -Path $bk -Force | Out-Null
foreach ($n in @('package.json', 'pnpm-lock.yaml', 'pnpm-workspace.yaml', 'cordis.patch.yml', 'cordis.yml')) {
  $src = Join-Path $profDir $n
  if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination (Join-Path $bk $n) -Force }
}
Write-Host "backup  : $bk"

# --- 2. install ---------------------------------------------------------------
$target = if ($PurgeTarball) { $PurgeTarball } else { $Source }
Write-Host "installing: $target"
$regArg = @()
if ($Registry) { $regArg = @("--registry=$Registry") }
& $dsh plugin --profile $Profile add $target @regArg
if ($LASTEXITCODE -ne 0) {
  Write-Warning "install failed (exit $LASTEXITCODE). backup kept at $bk"
  exit 1
}

# --- 3. post-install notes ----------------------------------------------------
Write-Host ''
Write-Host 'install command finished. next steps'
Write-Host '  1. this installer only backed up profile config and ran plugin add; no host patch was applied'
Write-Host '  2. later, if you explicitly apply a host patch in the plugin UI, follow its prompt for a full restart'
Write-Host '  3. check the plugin and host version, and inspect host resources for unexpected wrapper/.bak files'
Write-Host '  4. pwsh -NoProfile -File ..\..\plugin-manifest\verify.ps1 -Profile desktop -TwinProfile -OptionalName dsh-purge-community'
Write-Host '  5. after a host upgrade, revalidate compatibility and patch/backup state; upgrade or reinstall only if needed'
