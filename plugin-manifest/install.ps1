# install.ps1 - install the DSH third-party plugin set (18 packages)
# default mode = latest compatible version (dynamic); pass -LockFile to pin the
# exact versions recorded by an earlier run's install-snapshot.json. A lock file
# must cover every core package: missing, extra, empty or duplicate entries abort
# the run before anything is installed. The host version is gated the same way.
# optional extras live in ../optional/ and are NOT part of this set:
#   ../optional/boot-suite  (no risk, cosmetic)   ../optional/computer-use  (optional desktop control)   ../optional/purge  (risky, needs -IAcceptRisk)
# usage: pwsh -NoProfile -File install.ps1 -Profile desktop -DshCli '<path to dsh.cmd>'
param(
  [string]$Profile = 'desktop',
  [string]$DshCli = '',
  [string]$Registry = 'https://registry.npmmirror.com/',
  [string]$BackupRoot = '',
  [string]$LockFile = '',
  [string]$SnapshotPath = '',
  # explicit off switch: -SnapshotPath '' used to fall back to the default path,
  # so the documented way to skip the snapshot did not actually skip it
  [switch]$NoSnapshot,
  [switch]$AllowIncompatibleHost
)

$ErrorActionPreference = 'Stop'

# lock parsing/validation and the host-version matrix are dot-sourced so the tests
# can exercise them without touching a profile
. (Join-Path $PSScriptRoot 'lib/lock.ps1')
. (Join-Path $PSScriptRoot 'lib/host-compat.ps1')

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

# lock parsing (array or object form) lives in lib/lock.ps1; it is validated
# against $pkgs below, before the first package is touched.

$dsh = Resolve-DshCli $DshCli

# --- 0. host gate -----------------------------------------------------------
# installing 19 packages onto a host where one of them cannot even import wastes
# a backup and a full install run; refuse up front, and say what is known.
$dshVer = ''
try { $dshVer = Get-DshVersionToken ([string](& $dsh --version 2>$null | Out-String)) } catch { $dshVer = '' }
$compat = Get-HostCompat $dshVer
Write-Host ('host    : DSH {0}  ({1})' -f $(if ($dshVer) { $dshVer } else { 'unknown' }), $compat.Status)
if ($compat.Status -eq 'incompatible') {
  if ($AllowIncompatibleHost) {
    Write-Warning ('known-incompatible host: ' + $compat.Reason)
  } else {
    throw ('dsh {0} is a known-incompatible host: {1}. Pass -AllowIncompatibleHost to install anyway.' -f $dshVer, $compat.Reason)
  }
} elseif ($compat.Status -eq 'untested') {
  Write-Warning ('dsh {0} has not been verified with this package set; run verify.ps1 -BootProbe afterwards' -f $(if ($dshVer) { $dshVer } else { '(unknown)' }))
}

$dshHome = if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $env:USERPROFILE '.dsh' }
$profDir = Join-Path (Join-Path $dshHome 'profiles') $Profile
if (-not (Test-Path -LiteralPath $profDir)) {
  throw "profile directory not found: $profDir  (create one with: dsh web --from-default-profile $Profile)"
}
Write-Host "dsh CLI : $dsh"
Write-Host "profile : $Profile  ($profDir)"

# --- 1. package set and lock validation ---------------------------------------
# everything is checked before a backup directory or a single package is written:
# a bad lock or an unsupported host should leave no trace on the profile.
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
  'dsh-unlag',
  'dsh-skydive'
)

$lock = @{}
$mode = 'latest'
if ($LockFile) {
  $lockInfo = Read-LockFile $LockFile
  $lock = $lockInfo.Map
  # a combined lock file may also carry optional names (verify.ps1 -OptionalName
  # writes none, but a hand-written one can): tolerate them instead of calling
  # them extras, so one file can serve core + optional
  $optNames = @()
  $mf = Join-Path $PSScriptRoot 'plugins.json'
  if (Test-Path -LiteralPath $mf) {
    try {
      $optNames = @((Get-Content -LiteralPath $mf -Raw | ConvertFrom-Json).optional |
        Where-Object { $_ } | ForEach-Object { [string]$_.name })
    } catch { $optNames = @() }
  }
  $problems = @(Get-LockProblems $lockInfo $pkgs -AllowExtra $optNames)
  if ($problems.Count) {
    foreach ($x in $problems) { Write-Host ('lock    : ' + $x.Message) }
    throw ('lock file does not cover the core set ({0} problem(s)): {1}. Fix the file or drop -LockFile.' -f $problems.Count, $LockFile)
  }
  $mode = 'locked'
  Write-Host "lock    : $LockFile  ($($lock.Count) pinned packages, complete)"
}

# --- 2. rollback point --------------------------------------------------------
$ts = Get-Date -Format 'yyyyMMdd-HHmmss'
$bk = if ($BackupRoot) { Join-Path $BackupRoot ("backup-$Profile-$ts") } else { Join-Path (Join-Path $dshHome 'profiles') (".backup-$Profile-$ts") }
New-Item -ItemType Directory -Path $bk -Force | Out-Null
foreach ($n in @('package.json', 'pnpm-lock.yaml', 'pnpm-workspace.yaml', 'cordis.patch.yml', 'cordis.yml')) {
  $src = Join-Path $profDir $n
  if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination (Join-Path $bk $n) -Force }
}
Write-Host "backup  : $bk"

# --- 3. install (names only, no versions) -------------------------------------
$regArg = @()
if ($Registry) { $regArg = @("--registry=$Registry") }

$failed = @()
for ($i = 0; $i -lt $pkgs.Count; $i++) {
  $p = $pkgs[$i]
  # validated above: in locked mode every package has a non-empty pin
  $spec = if ($mode -eq 'locked') { ('{0}@{1}' -f $p, $lock[$p]) } else { $p }
  $tag = '[{0}/{1}] {2}' -f ($i + 1), $pkgs.Count, $spec
  Write-Host "$tag  installing ..."
  & $dsh plugin --profile $Profile add $spec @regArg
  if ($LASTEXITCODE -ne 0) {
    Write-Warning "$tag  FAILED (exit $LASTEXITCODE) - retry this package alone"
    $failed += $p
  }
}

# --- 4. result snapshot -------------------------------------------------------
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
# $dshVer was captured by the host gate, before anything was installed
$snapPath = if ($NoSnapshot) { '' } elseif ($SnapshotPath) { $SnapshotPath } else { Join-Path $bk 'install-snapshot.json' }
$snap = [ordered]@{
  profile     = $Profile
  mode        = $mode
  registry    = $Registry
  dshVersion  = $dshVer
  hostCompat  = $compat.Status
  lockFile    = $(if ($LockFile) { (Resolve-Path -LiteralPath $LockFile).Path } else { '' })
  # the snapshot records direct dependencies only: pnpm's transitive tree is not
  # reproduced here, so a locked reinstall is reproducible, not bit-identical
  locksTransitiveDependencies = $false
  generatedAt = (Get-Date).ToString('o')
  packages    = $entries
}
if ($snapPath) {
  $snap | ConvertTo-Json -Depth 6 | Set-Content -LiteralPath $snapPath -Encoding utf8
  Write-Host "snapshot: $snapPath"
} else {
  Write-Host 'snapshot: disabled (-NoSnapshot)'
}

# --- 4b. locked mode: the result must match the lock --------------------------
$drift = @()
if ($mode -eq 'locked') {
  foreach ($e in $entries) {
    $want = $lock[$e.name]
    if ($want -and ($e.version -ne $want)) { $drift += ('{0}: want {1}, got {2}' -f $e.name, $want, $e.version) }
  }
  foreach ($d in $drift) { Write-Warning ('version drift: ' + $d) }
}

# --- 5. summary ---------------------------------------------------------------
Write-Host ''
Write-Host '=== summary ==='
Write-Host ('mode      : {0}' -f $mode)
Write-Host ('host      : DSH {0} ({1})' -f $(if ($dshVer) { $dshVer } else { 'unknown' }), $compat.Status)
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
Write-Host '  3. run verify.ps1 (desktop app: add -TwinProfile and -BootProbe), expect 18 packages and 30 mount ids'
Write-Host '     optional extras installed? add -IncludeOptional (21 packages) or -OptionalName <pkg>'
Write-Host '     pinned install? pass -LockFile <the lock file> to verify.ps1 to flag version drift'
Write-Host '  4. optional extras are NOT installed here - see ../optional/README.md (boot-suite: low risk; computer-use: optional; purge: high risk)'
Write-Host '  5. reuse the snapshot next time: -LockFile <the install-snapshot.json printed above>'
if ($failed.Count) { exit 1 }
if ($mode -eq 'locked' -and $drift.Count) { exit 2 }
exit 0
