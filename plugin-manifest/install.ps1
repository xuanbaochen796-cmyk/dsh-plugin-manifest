# install.ps1 - install the DSH third-party plugin set (21 packages, no version pins)
# usage: pwsh -NoProfile -File install.ps1 -Profile desktop -DshCli '<path to dsh.cmd>' -PurgeTarball '<release .tgz url>'
param(
  [string]$Profile = 'desktop',
  [string]$DshCli = '',
  [string]$Registry = 'https://registry.npmmirror.com/',
  [string]$PurgeTarball = '',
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
if (-not (Test-Path -LiteralPath $profDir)) {
  throw "profile directory not found: $profDir  (create one with: dsh web --from-default-profile $Profile)"
}
Write-Host "dsh CLI : $dsh"
Write-Host "profile : $Profile  ($profDir)"

# --- 1. rollback point --------------------------------------------------------
$ts = Get-Date -Format 'yyyyMMdd-HHmmss'
$bk = if ($BackupRoot) { Join-Path $BackupRoot ("backup-$Profile-$ts") } else { Join-Path (Join-Path $dshHome 'profiles') (".backup-$Profile-$ts") }
New-Item -ItemType Directory -Path $bk -Force | Out-Null
foreach ($n in @('package.json', 'pnpm-lock.yaml', 'pnpm-workspace.yaml', 'cordis.patch.yml', 'cordis.yml')) {
  $src = Join-Path $profDir $n
  if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination (Join-Path $bk $n) -Force }
}
Write-Host "backup  : $bk"

# --- 2. install (names only, no versions) -------------------------------------
$pkgs = @(
  'dsh-whale-widget',
  'dshmarket',
  'dsh-better-sidebar',
  'dsh-context',
  'dsh-prompt-enhance',
  'billion-context',
  '@michengai/dsh-archive-manager',
  'dsh-free-search',
  'dsh-univer-office',
  'dsh-status-rotator',
  'dsh-cost-meter',
  'dsh-mnemon',
  '@michengai/dsh-btw',
  'dsh-ops',
  'dsh-rewind-plugin',
  'dsh-boot-suite',
  '@changfenhuang/dsh-genui',
  '@michengai/dsh-skills-manager',
  '@copylee/dsh-computer-use',
  'dsh-unlag',
  'dsh-purge-community'
)

$regArg = @()
if ($Registry) { $regArg = @("--registry=$Registry") }

$failed = @()
$skipped = @()
for ($i = 0; $i -lt $pkgs.Count; $i++) {
  $p = $pkgs[$i]
  $tag = '[{0}/{1}] {2}' -f ($i + 1), $pkgs.Count, $p
  if ($p -eq 'dsh-purge-community') {
    if (-not $PurgeTarball) {
      Write-Host "$tag  SKIP  (not published on npm - pass -PurgeTarball <release .tgz URL>)"
      $skipped += $p
      continue
    }
    Write-Host "$tag  installing from $PurgeTarball"
    & $dsh plugin --profile $Profile add $PurgeTarball @regArg
  } else {
    Write-Host "$tag  installing ..."
    & $dsh plugin --profile $Profile add $p @regArg
  }
  if ($LASTEXITCODE -ne 0) {
    Write-Warning "$tag  FAILED (exit $LASTEXITCODE) - retry this package alone"
    $failed += $p
  }
}

# --- 3. summary ---------------------------------------------------------------
Write-Host ''
Write-Host '=== summary ==='
Write-Host ('requested : {0}' -f $pkgs.Count)
Write-Host ('failed    : {0}' -f ($(if ($failed.Count) { $failed -join ', ' } else { 'none' })))
if ($skipped.Count) { Write-Host ('skipped   : {0}' -f ($skipped -join ', ')) }
if ($failed.Count) {
  Write-Warning ('retry with: & "{0}" plugin --profile {1} add <package>' -f $dsh, $Profile)
}
Write-Host ''
Write-Host 'next steps'
Write-Host '  1. restart the host: desktop app = quit and start the app again; web profile = restart dsh web'
Write-Host '  2. dsh-univer-office: point it at a real Chrome (see README, section univer)'
Write-Host '  3. run verify.ps1 (desktop app: add -TwinProfile), expect 21 packages and 37 mount ids'
if ($failed.Count) { exit 1 }
