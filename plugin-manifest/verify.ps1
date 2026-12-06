# verify.ps1 - assert every expected mount id appears exactly once in --dump-config
# usage: pwsh -NoProfile -File verify.ps1 -Profile desktop -TwinProfile        (desktop app)
#        pwsh -NoProfile -File verify.ps1 -Profile <P>                          (web profile)
param(
  [string]$Profile = 'desktop',
  [string]$DshCli = '',
  [string]$DumpPath = 'dump-config-after.yml',
  [string]$Manifest = '',
  [switch]$TwinProfile,
  [switch]$IncludeOptional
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

$manifestPath = if ($Manifest) { $Manifest } else { Join-Path $PSScriptRoot 'plugins.json' }
if (-not (Test-Path -LiteralPath $manifestPath)) { throw "manifest not found: $manifestPath" }
$m = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
$ids = @($m.mountIds)
$expectPkgs = [int]$m.counts.packages
if ($IncludeOptional) {
  foreach ($o in @($m.optional | Where-Object { $_ })) {
    $ids += @($o.ids)
    $expectPkgs += 1
  }
}
Write-Host "manifest: $manifestPath  ($($ids.Count) ids, $expectPkgs packages, optional $(if ($IncludeOptional) { 'included' } else { 'excluded' }))"

# --- 1. dump the effective tree ----------------------------------------------
if ($TwinProfile) {
  $twinName = "$Profile-verify"
  $twinDir = Join-Path (Join-Path $dshHome 'profiles') $twinName
  Write-Host "twin profile: $twinDir"
  New-Item -ItemType Directory -Path $twinDir -Force | Out-Null
  foreach ($n in @('package.json', 'pnpm-workspace.yaml', 'pnpm-lock.yaml', 'cordis.patch.yml', 'cordis.yml')) {
    $src = Join-Path $profDir $n
    if (Test-Path -LiteralPath $src) { Copy-Item -LiteralPath $src -Destination (Join-Path $twinDir $n) -Force }
  }
  $nmSrc = Join-Path $profDir 'node_modules'
  $nmDst = Join-Path $twinDir 'node_modules'
  if ((Test-Path -LiteralPath $nmSrc) -and -not (Test-Path -LiteralPath $nmDst)) {
    New-Item -ItemType Junction -Path $nmDst -Target $nmSrc | Out-Null
  }
  try {
    & $dsh --profile $twinName --dump-config | Set-Content -LiteralPath $DumpPath -Encoding utf8
  }
  finally {
    if (Test-Path -LiteralPath $nmDst) { & cmd /c ('rmdir "' + $nmDst + '"') | Out-Null }
    Remove-Item -LiteralPath $twinDir -Recurse -Force -ErrorAction SilentlyContinue
  }
} else {
  & $dsh --profile $Profile --dump-config | Set-Content -LiteralPath $DumpPath -Encoding utf8
}
if (-not (Test-Path -LiteralPath $DumpPath)) { throw "dump failed, no file at $DumpPath" }
$dumpText = Get-Content -LiteralPath $DumpPath -Raw

# --- 2. package list (gate check) --------------------------------------------
$listText = (& $dsh plugin --profile $Profile list 2>&1 | Out-String)
$incompat = ([regex]::Matches($listText, 'incompatible with')).Count
$pkgCount = -1
if ($listText -match '(\d+)\s+packages') { $pkgCount = [int]$Matches[1] }

# --- 3. exact mount id check -------------------------------------------------
$bad = @()
Write-Host ''
Write-Host ('{0,-34} {1}' -f 'mount id', 'count')
foreach ($id in $ids) {
  $pat = '^\s*- id: ' + [regex]::Escape($id) + '\s*$'
  $n = ([regex]::Matches($dumpText, $pat, [System.Text.RegularExpressions.RegexOptions]::Multiline)).Count
  Write-Host ('{0,-34} {1}' -f $id, $n)
  if ($n -ne 1) { $bad += ('{0}={1}' -f $id, $n) }
}

# --- 4. verdict --------------------------------------------------------------
Write-Host ''
Write-Host ('packages listed : {0}  (expected {1})' -f $pkgCount, $expectPkgs)
Write-Host ('incompatible    : {0}  (expected 0)' -f $incompat)
Write-Host ('ids off-spec    : {0}  (expected 0)' -f $bad.Count)
$ok = ($bad.Count -eq 0 -and $incompat -eq 0 -and $pkgCount -eq $expectPkgs)
if ($ok) {
  Write-Host 'RESULT: OK'
  exit 0
}
if ($bad.Count) { Write-Warning ('ids not matched exactly once: ' + ($bad -join ', ')) }
Write-Host 'RESULT: FAIL'
exit 1
