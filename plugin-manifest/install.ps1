# install.ps1 - install the DSH third-party plugin set (19 packages)
# default mode = latest compatible version (dynamic); pass -LockFile to pin the
# exact versions recorded by an earlier run's install-snapshot.json
# optional extras live in ../optional/ and are NOT part of this set:
#   ../optional/boot-suite  (no risk, cosmetic)   ../optional/purge  (risky, needs -IAcceptRisk)
# usage: pwsh -NoProfile -File install.ps1 -Profile desktop -DshCli '<path to dsh.cmd>'
param(
  [string]$Profile = 'desktop',
  [string]$DshCli = '',
  [string]$Registry = 'https://registry.npmmirror.com/',
  [string]$BackupRoot = '',
  [string]$LockFile = '',
  [string]$SnapshotPath = ''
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

# accepts either { "packages": [ { "name": ..., "version": ... } ] } (this script's snapshot)
# or { "packages": { "<name>": "<version>" } } (hand-written lock)
function Read-Lock([string]$p) {
  if (-not $p) { return @{} }
  if (-not (Test-Path -LiteralPath $p)) { throw "lock file not found: $p" }
  $o = Get-Content -LiteralPath $p -Raw | ConvertFrom-Json
  $map = @{}
  if ($null -ne $o.packages) {
    if ($o.packages -is [System.Array]) {
      foreach ($e in $o.packages) { if ($e.name) { $map[[string]$e.name] = [string]$e.version } }
    } else {
      foreach ($kv in $o.packages.PSObject.Properties) { $map[[string]$kv.Name] = [string]$kv.Value }
    }
  }
  return $map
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
  '@changfenhuang/dsh-genui',
  '@michengai/dsh-skills-manager',
  '@copylee/dsh-computer-use',
  'dsh-unlag'
)

$lock = @{}
$mode = 'latest'
if ($LockFile) {
  $lock = Read-Lock $LockFile
  $mode = 'locked'
  Write-Host "lock    : $LockFile  ($($lock.Count) pinned packages)"
}

$regArg = @()
if ($Registry) { $regArg = @("--registry=$Registry") }

$failed = @()
for ($i = 0; $i -lt $pkgs.Count; $i++) {
  $p = $pkgs[$i]
  $spec = $p
  if ($lock.ContainsKey($p) -and $lock[$p]) { $spec = ('{0}@{1}' -f $p, $lock[$p]) }
  $tag = '[{0}/{1}] {2}' -f ($i + 1), $pkgs.Count, $spec
  Write-Host "$tag  installing ..."
  & $dsh plugin --profile $Profile add $spec @regArg
  if ($LASTEXITCODE -ne 0) {
    Write-Warning "$tag  FAILED (exit $LASTEXITCODE) - retry this package alone"
    $failed += $p
  }
}

# --- 3. result snapshot -------------------------------------------------------
# records what is actually installed, not what was requested: a dynamic install
# can resolve to a different version next time, and that difference is the only
# way to reproduce this machine later.
$entries = @()
foreach ($p in $pkgs) {
  $ver = $null
  $pj = Join-Path (Join-Path (Join-Path $profDir 'node_modules') $p) 'package.json'
  if (Test-Path -LiteralPath $pj) {
    try { $ver = (Get-Content -LiteralPath $pj -Raw | ConvertFrom-Json).version } catch { $ver = $null }
  }
  $entries += [ordered]@{ name = $p; version = $ver; installed = ($null -ne $ver) }
}
$dshVer = ''
try { $dshVer = [string](& $dsh --version 2>$null | Select-Object -First 1) } catch { $dshVer = '' }
$snapPath = if ($SnapshotPath) { $SnapshotPath } else { Join-Path $bk 'install-snapshot.json' }
$snap = [ordered]@{
  profile     = $Profile
  mode        = $mode
  registry    = $Registry
  dshVersion  = $dshVer.Trim()
  generatedAt = (Get-Date).ToString('o')
  packages    = $entries
}
$snap | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $snapPath -Encoding utf8
Write-Host "snapshot: $snapPath"

# --- 3b. locked mode: the result must match the lock --------------------------
$drift = @()
if ($mode -eq 'locked') {
  foreach ($e in $entries) {
    $want = $lock[$e.name]
    if ($want -and ($e.version -ne $want)) { $drift += ('{0}: want {1}, got {2}' -f $e.name, $want, $e.version) }
  }
  foreach ($d in $drift) { Write-Warning ('version drift: ' + $d) }
}

# --- 4. summary ---------------------------------------------------------------
Write-Host ''
Write-Host '=== summary ==='
Write-Host ('mode      : {0}' -f $mode)
Write-Host ('requested : {0}' -f $pkgs.Count)
Write-Host ('failed    : {0}' -f ($(if ($failed.Count) { $failed -join ', ' } else { 'none' })))
if ($mode -eq 'locked') { Write-Host ('drift     : {0}' -f ($(if ($drift.Count) { $drift.Count } else { 'none' }))) }
if ($failed.Count) {
  Write-Warning ('retry with: & "{0}" plugin --profile {1} add <package>' -f $dsh, $Profile)
}
Write-Host ''
Write-Host 'next steps'
Write-Host '  1. restart the host: desktop app = quit and start the app again; web profile = restart dsh web'
Write-Host '  2. dsh-univer-office: point it at a real Chrome (see README, section univer)'
Write-Host '  3. run verify.ps1 (desktop app: add -TwinProfile and -BootProbe), expect 19 packages and 31 mount ids'
Write-Host '  4. optional extras are NOT installed here - see ../optional/README.md (boot-suite: no risk; purge: risky)'
Write-Host '  5. reuse the snapshot next time: -LockFile <the install-snapshot.json printed above>'
if ($failed.Count) { exit 1 }
if ($mode -eq 'locked' -and $drift.Count) { exit 2 }
exit 0
