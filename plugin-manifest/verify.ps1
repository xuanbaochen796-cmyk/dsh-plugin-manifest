# verify.ps1 - assert every expected mount id appears exactly once in --dump-config
# usage: pwsh -NoProfile -File verify.ps1 -Profile desktop -TwinProfile        (desktop app)
#        pwsh -NoProfile -File verify.ps1 -Profile <P>                          (web profile)
#        add -BootProbe to also boot the profile headless and fail on import errors;
#        with -TwinProfile the probe boots the twin, because the Electron app owns
#        the real desktop profile and refuses to let a CLI boot it.
param(
  [string]$Profile = 'desktop',
  [string]$DshCli = '',
  [string]$DumpPath = 'dump-config-after.yml',
  [string]$Manifest = '',
  [switch]$TwinProfile,
  [switch]$IncludeOptional,
  [string[]]$OptionalName = @(),
  [string]$LockFile = '',
  [switch]$BootProbe,
  [int]$BootTimeout = 120
)

$ErrorActionPreference = 'Stop'

# dsh writes UTF-8 (the box-drawing glyphs in `plugin list` are not ASCII), while
# Windows PowerShell may decode native stdout with the legacy console code page
# (936 on this host). Decode native output as UTF-8 so the list parser sees the tree.
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$OutputEncoding = [System.Text.UTF8Encoding]::new($false)

# probe evaluation and lock parsing live in lib/ so they can be tested on their own
. (Join-Path $PSScriptRoot 'lib/boot-probe.ps1')
. (Join-Path $PSScriptRoot 'lib/lock.ps1')
. (Join-Path $PSScriptRoot 'lib/selection.ps1')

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

# remove a twin profile without ever recursing through its node_modules junction
function Remove-Twin([string]$dir) {
  if (-not (Test-Path -LiteralPath $dir)) { return }
  $nm = Join-Path $dir 'node_modules'
  if (Test-Path -LiteralPath $nm) {
    & cmd /c ('rmdir "' + $nm + '"') | Out-Null
    # fail closed: if the junction survived, -Recurse below would walk INTO it
    # and delete the real profile's node_modules (every installed plugin)
    if (Test-Path -LiteralPath $nm) { throw ("twin teardown aborted: could not unlink " + $nm + " - remove it by hand, nothing was deleted") }
  }
  Remove-Item -LiteralPath $dir -Recurse -Force -ErrorAction SilentlyContinue
}

$dsh = Resolve-DshCli $DshCli
$dshHome = if ($env:DSH_HOME) { $env:DSH_HOME } else { Join-Path $env:USERPROFILE '.dsh' }
$profDir = Join-Path (Join-Path $dshHome 'profiles') $Profile
if (-not (Test-Path -LiteralPath $profDir)) { throw "profile directory not found: $profDir" }

$manifestPath = if ($Manifest) { $Manifest } else { Join-Path $PSScriptRoot 'plugins.json' }
if (-not (Test-Path -LiteralPath $manifestPath)) { throw "manifest not found: $manifestPath" }
$m = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
$ids = @($m.mountIds)
$core = @($m.packages | ForEach-Object { [string]$_.name })
$optAll = @($m.optional | Where-Object { $_ })
$optNames = @($optAll | ForEach-Object { [string]$_.name })

# optional extras are opt-in one name at a time: -IncludeOptional takes all of
# them, -OptionalName takes the ones named. Everything else stays out of scope,
# so installing purge does not force boot-suite in just to pass verification.
# -OptionalName overrides -IncludeOptional (not merged): naming one optional
# package must not silently pull in the other.
$optSel = @(Resolve-OptionalSelection -All $optAll -IncludeAll:$IncludeOptional -Names $OptionalName)
$expectPkgs = @($core)
foreach ($o in $optSel) { $ids += @($o.ids); $expectPkgs += [string]$o.name }
$optLabel = if ($optSel.Count) { 'included: ' + (($optSel | ForEach-Object { $_.name }) -join ', ') } else { 'excluded' }
Write-Host "manifest: $manifestPath  ($($ids.Count) ids, $($expectPkgs.Count) packages, optional $optLabel)"

$probeTarget = $Profile
$twinDir = $null

try {
  # --- 1. dump the effective tree (through a twin when the app owns the profile)
  if ($TwinProfile) {
    $probeTarget = "$Profile-verify"
    $twinDir = Join-Path (Join-Path $dshHome 'profiles') $probeTarget
    Write-Host "twin profile: $twinDir"
    Remove-Twin $twinDir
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
  }
  if ($BootProbe -and -not $TwinProfile -and $Profile -eq 'desktop') {
    Write-Warning 'profile "desktop" is owned by the Electron app and refuses to boot from the CLI; pass -TwinProfile'
  }
  & $dsh --profile $probeTarget --dump-config | Set-Content -LiteralPath $DumpPath -Encoding utf8
  # a failed dump used to leave an empty file that only looked present
  if ($LASTEXITCODE -ne 0) { throw "dump-config failed (exit $LASTEXITCODE) for profile $probeTarget" }
  if (-not (Test-Path -LiteralPath $DumpPath)) { throw "dump failed, no file at $DumpPath" }
  if ((Get-Item -LiteralPath $DumpPath).Length -eq 0) { throw "dump is empty: $DumpPath" }
  $dumpText = Get-Content -LiteralPath $DumpPath -Raw

  # --- 2. package list (gate check) ------------------------------------------
  $listText = (& $dsh plugin --profile $Profile list 2>&1 | Out-String)
  $incompat = ([regex]::Matches($listText, 'incompatible with')).Count

# every line is "├── name@version" (or "└──"); parsing lives in lib/selection.ps1
  $installed = ConvertFrom-PluginList $listText
  $listParseOk = ($installed.Count -gt 0)
  if (-not $listParseOk) { Write-Warning 'plugin list produced zero packages (empty or unparseable output)' }
  $pkgCount = $installed.Count
  $missing = @($expectPkgs | Where-Object { -not $installed.Contains($_) })
  # a known optional package that was not selected is out of scope, not extra:
  # otherwise installing purge makes every '-OptionalName boot-suite' run FAIL
  $extra = @($installed.Keys | Where-Object { ($expectPkgs -notcontains $_) -and ($optNames -notcontains $_) })
  $outOfScope = @($installed.Keys | Where-Object { ($expectPkgs -notcontains $_) -and ($optNames -contains $_) })

# a count can match while a package is missing and another one is extra; a lock
# file turns that into a per-name, per-version statement.
  $drift = @()
  $lockProblems = @()
  if ($LockFile) {
    $lockInfo = Read-LockFile $LockFile
    # reading the lock is not checking it: a missing, empty, duplicated or
    # extra entry used to pass silently because only same-name drift was compared
    # the lock is a statement about the core set: an optional package is not
    # part of it. Pinning one is honoured (drift is still checked), leaving it
    # out is a note - otherwise core lock + optional verify could never pass.
    $lockProblems = @(Get-LockProblems $lockInfo $core -AllowExtra $optNames)
    foreach ($o in $optSel) {
      if (-not $lockInfo.Map.Contains([string]$o.name)) { Write-Warning ('lock: optional not pinned (soft): ' + $o.name) }
    }
    foreach ($lp in $lockProblems) { Write-Warning ('lock: ' + $lp.Message) }
    foreach ($n in $expectPkgs) {
      $want = [string]$lockInfo.Map[$n]
      if ($want -and $installed.Contains($n) -and $installed[$n] -ne $want) {
        $drift += ('{0}: want {1}, got {2}' -f $n, $want, $installed[$n])
      }
    }
  }

  # --- 3. exact mount id check -----------------------------------------------
  $bad = @()
  Write-Host ''
  Write-Host ('{0,-34} {1}' -f 'mount id', 'count')
  foreach ($id in $ids) {
    $pat = '^\s*- id: ' + [regex]::Escape($id) + '\s*$'
    $n = ([regex]::Matches($dumpText, $pat, [System.Text.RegularExpressions.RegexOptions]::Multiline)).Count
    Write-Host ('{0,-34} {1}' -f $id, $n)
    if ($n -ne 1) { $bad += ('{0}={1}' -f $id, $n) }
  }

  # --- 3b. optional boot probe: entries that mount but fail to import --------
  # dump-config only composes the tree; it never imports a plugin, so a package
  # whose entry crashes on import still shows up as a healthy id. Boot the target
  # profile headless, watch the activation report, then kill it.
  $probe = $null
  if ($BootProbe) {
    $stamp = [guid]::NewGuid().ToString('N')
    $bootOut = Join-Path $env:TEMP "dsh-boot-$stamp.out.log"
    $bootErr = Join-Path $env:TEMP "dsh-boot-$stamp.err.log"
    $wrapper = Join-Path $env:TEMP "dsh-boot-$stamp.cmd"
    $bootLine = '@"' + $dsh + '" --profile ' + $probeTarget + ' --host 127.0.0.1 --port 0 --no-open'
    Set-Content -LiteralPath $wrapper -Value $bootLine -Encoding ASCII
    Write-Host ''
    Write-Host "boot probe: loading '$probeTarget' headless (checks runtime imports) ..."
    $proc = Start-Process -FilePath $env:ComSpec -ArgumentList @('/c', $wrapper) -RedirectStandardOutput $bootOut -RedirectStandardError $bootErr -PassThru -WindowStyle Hidden
    $deadline = (Get-Date).AddSeconds($BootTimeout)
    $state = 'timeout'
    while ((Get-Date) -lt $deadline) {
      Start-Sleep -Milliseconds 400
      if ($proc.HasExited) { $state = 'exited'; break }
      foreach ($f in @($bootOut, $bootErr)) {
        if ((Test-Path -LiteralPath $f) -and (Select-String -LiteralPath $f -Pattern 'dsh web: http' -Quiet -ErrorAction SilentlyContinue)) { $state = 'ready'; break }
      }
      if ($state -eq 'ready') { break }
    }
    Start-Sleep -Seconds 3
    # ready is a moment, not a state: record whether the process survived the
    # window as its own fact, and ask the port the ready line printed. Before
    # this, a host that printed ready and died 1s later still passed.
    $postReady = if ($proc.HasExited) { 'exited' } else { 'alive' }
    $bootText = ''
    foreach ($f in @($bootOut, $bootErr)) {
      if (Test-Path -LiteralPath $f) { $bootText += (Get-Content -LiteralPath $f -Raw -ErrorAction SilentlyContinue) + "`n" }
    }
    $http = 'skipped'
    $um = [regex]::Match($bootText, 'dsh web: (http://[^\s'']+)')
    if ($state -eq 'ready' -and $postReady -eq 'alive' -and $um.Success) {
      $bootUrl = $um.Groups[1].Value.TrimEnd('/')
      try {
        # any status code proves the HTTP layer answers; only a transport error fails
        $null = Invoke-WebRequest -Uri $bootUrl -TimeoutSec 5 -NoProxy -SkipHttpErrorCheck -ErrorAction Stop
        $http = 'ok'
      } catch { $http = 'fail: ' + $_.Exception.Message }
    }
    if (-not $proc.HasExited) { & taskkill /PID $proc.Id /T /F 2>$null | Out-Null }
    $probe = Get-BootProbeReport -State $state -LogText $bootText -PostReady $postReady -Http $http
    Write-Host ('boot probe      : {0}  (expected ready; stable {1}, http {2})' -f $state, $postReady, $http)
    foreach ($line in $probe.FailLines) { Write-Warning $line }
    foreach ($p in $probe.Problems) { Write-Warning ('boot probe: ' + $p) }
    foreach ($f in @($bootOut, $bootErr, $wrapper)) { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue }
  }

  # --- 4. verdict ------------------------------------------------------------
  # four separate facts, never merged into one: did the packages install, did the
  # ids mount, did the host boot cleanly, and is the whole thing acceptable.
  Write-Host ''
  $lockOk = ($lockProblems.Count -eq 0)
  # counted in scope: an installed optional that nobody selected is not part of
  # this run's expected set, so it must not break the count either
  $inScope = $pkgCount - $outOfScope.Count
  $installOk = $listParseOk -and ($missing.Count -eq 0) -and ($inScope -eq $expectPkgs.Count) -and ($drift.Count -eq 0) -and $lockOk
  $gateOk = ($incompat -eq 0)
  $mountOk = ($bad.Count -eq 0) -and $gateOk
  $ok = $installOk -and $mountOk

  if ($missing.Count) { Write-Warning ('missing packages: ' + ($missing -join ', ')) }
  if ($outOfScope.Count) { Write-Host ('note     : optional installed but not selected (out of scope): ' + ($outOfScope -join ', ')) }
  if ($extra.Count) { Write-Warning ('extra packages (not in the expected set): ' + ($extra -join ', ')) }
  foreach ($d in $drift) { Write-Warning ('version drift: ' + $d) }
  Write-Host ('install  : listed {0} ({1} in scope, expected {2}), missing {3}, extra {4}, drift {5} -> {6}' -f $pkgCount, $inScope, $expectPkgs.Count, $missing.Count, $extra.Count, $drift.Count, $(if ($installOk) { 'ok' } else { 'FAIL' }))
  if ($LockFile) { Write-Host ('lock     : problems {0} -> {1}' -f $lockProblems.Count, $(if ($lockOk) { 'ok' } else { 'FAIL' })) } else { Write-Host 'lock     : not checked (no -LockFile)' }
  Write-Host ('mount    : ids off-spec {0}, incompatible {1} -> {2}' -f $bad.Count, $incompat, $(if ($mountOk) { 'ok' } else { 'FAIL' }))
  if ($BootProbe) {
    if ($null -eq $probe) { $probe = Get-BootProbeReport -State '' -LogText '' }
    Write-Host ('boot     : state {0}, activation {1}, import failures {2}, unresolved bundles {3} -> {4}' -f $probe.State, $probe.Activation, $probe.ImportFail, $probe.BundleResolve, $(if ($probe.Passed) { 'ok' } else { 'FAIL' }))
    $ok = ($ok -and $probe.Passed)
  } else {
    Write-Host 'boot     : probe not run (-BootProbe off) -> not checked'
  }
  Write-Host ('overall  : {0}' -f $(if ($ok) { 'OK' } else { 'FAIL' }))
}
finally {
  if ($twinDir) { Remove-Twin $twinDir }
}

if ($ok) {
  Write-Host 'RESULT: OK'
  exit 0
}
if ($bad.Count) { Write-Warning ('ids not matched exactly once: ' + ($bad -join ', ')) }
if ($missing -and $missing.Count) { Write-Warning ('missing packages: ' + ($missing -join ', ')) }
Write-Host 'RESULT: FAIL'
exit 1
