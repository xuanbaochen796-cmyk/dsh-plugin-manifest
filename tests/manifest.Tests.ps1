# manifest.Tests.ps1 - invariants across manifest, scripts, docs and security records
# run: pwsh -NoProfile -File tests/manifest.Tests.ps1     (exit 0 = all pass)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$script:fail = 0
function Check([string]$name, [bool]$ok, [string]$detail = '') {
  if ($ok) { Write-Host ('  PASS  ' + $name) }
  else { $script:fail++; Write-Host ('  FAIL  ' + $name + '  ' + $detail) }
}
function Read-Text([string]$rel) {
  $p = Join-Path $root $rel
  if (-not (Test-Path -LiteralPath $p)) { return $null }
  return (Get-Content -LiteralPath $p -Raw)
}

Write-Host 'manifest: invariants'

$mjPath = Join-Path $root 'plugin-manifest/plugins.json'
$m = Get-Content -LiteralPath $mjPath -Raw | ConvertFrom-Json
$pkgs = @($m.packages)
$ids = @($m.mountIds)
$opt = @($m.optional | Where-Object { $_ })

Check 'counts.packages == packages.length' ([int]$m.counts.packages -eq $pkgs.Count) ('{0} vs {1}' -f $m.counts.packages, $pkgs.Count)
Check 'counts.mountIds == mountIds.length' ([int]$m.counts.mountIds -eq $ids.Count)
Check 'counts.enabled + counts.disabled == mountIds' (([int]$m.counts.enabled + [int]$m.counts.disabled) -eq $ids.Count)
Check 'mountIds are unique' (($ids | Sort-Object -Unique).Count -eq $ids.Count)

$pkgIds = @()
foreach ($p in $pkgs) { $pkgIds += @($p.ids) }
Check 'package ids equal mountIds set' ((($pkgIds | Sort-Object -Unique) -join ',') -eq (($ids | Sort-Object -Unique) -join ','))
Check 'no optional id leaks into mountIds' (@($opt | ForEach-Object { $_.ids } | Where-Object { $ids -contains $_ }).Count -eq 0)
Check 'every optional entry has risk/ids/installer/riskDoc' (@($opt | Where-Object { -not $_.risk -or -not $_.ids -or -not $_.installer -or -not $_.riskDoc }).Count -eq 0)
Check 'every optional risk is none|low|high' (@($opt | Where-Object { $_.risk -notin @('none', 'low', 'high') }).Count -eq 0)
foreach ($o in $opt) {
  Check ('optional installer exists: ' + $o.installer) (Test-Path -LiteralPath (Join-Path $root $o.installer))
  Check ('optional risk doc exists: ' + $o.riskDoc) (Test-Path -LiteralPath (Join-Path $root $o.riskDoc))
}

# install.ps1 hard-coded list must match the manifest, in order
$inst = Read-Text 'plugin-manifest/install.ps1'
$blk = ([regex]::Match($inst, '(?s)\$pkgs\s*=\s*@\((.*?)\n\)')).Groups[1].Value
$instPkgs = @([regex]::Matches($blk, "'([^']+)'") | ForEach-Object { $_.Groups[1].Value })
Check 'install.ps1 package list == manifest order' (($instPkgs -join ',') -eq (($pkgs | ForEach-Object { $_.name }) -join ','))

# the plain name list and the README table
$names = @((Read-Text '插件名单.md').Trim() -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ })
Check '插件名单.md lines == packages' ($names.Count -eq $pkgs.Count) ('{0} vs {1}' -f $names.Count, $pkgs.Count)
$readme = Read-Text 'README.md'
$rows = ([regex]::Matches($readme, '(?m)^\|\s*\d+\s*\|')).Count
Check 'README plugin table rows == packages' ($rows -eq $pkgs.Count) ('{0} vs {1}' -f $rows, $pkgs.Count)

# optional plugins must be reviewed, individually, in the security record
$sec = Read-Text 'docs/OPTIONAL_PLUGIN_SECURITY.md'
Check 'docs/OPTIONAL_PLUGIN_SECURITY.md exists' ($null -ne $sec)
foreach ($o in $opt) {
  Check ('security record covers ' + $o.name) ($null -ne $sec -and $sec.Contains($o.name))
}

# project-level safety documents required for release
foreach ($f in @('DISCLAIMER.md', 'SECURITY.md', 'CONTRIBUTING.md', 'CHANGELOG.md', 'docs/OPTIONAL_PLUGIN_SECURITY.md', '.github/workflows/ci.yml')) {
  Check ('required file: ' + $f) (Test-Path -LiteralPath (Join-Path $root $f))
}

# no absolute user paths or obvious secrets in tracked text
# git is the normal source list; a ZIP checkout has no git, and $ErrorActionPreference
# is Stop here, so an unhandled CommandNotFoundException would abort the whole suite
$tracked = @()
try { $tracked = @(& git -C $root ls-files 2>$null) } catch { $tracked = @() }
if ($tracked.Count -eq 0) {
  Write-Host '  note  git unavailable - walking the file tree instead'
  $tracked = @(Get-ChildItem -LiteralPath $root -Recurse -File -ErrorAction SilentlyContinue |
    ForEach-Object { $_.FullName.Substring($root.Length + 1) } |
    Where-Object { $_ -notmatch '^(\.git|node_modules|toolchain/offline)[\\/]' -and $_ -ne 'README-For-Me.md' -and $_ -notmatch '^_脚本[\\/]' })
}
$bad = @()
foreach ($rel in $tracked) {
  if ($rel -match '\.(png|jpg|jpeg|gif|webp|pdf|docx|xlsx|pptx|whl|msi|exe)$') { continue }
  $t = Read-Text $rel
  if ($null -eq $t) { continue }
  if ($t -match 'C:\\Users\\[^\\\r\n]+' -or $t -match 'D:\\software') { $bad += ($rel + ' (absolute user path)') }
  if ($t -match 'sk-[A-Za-z0-9]{20,}') { $bad += ($rel + ' (api key)') }
}
Check 'no absolute user paths / api keys in tracked files' ($bad.Count -eq 0) ($bad -join '; ')

# lib helpers: a lock file must cover the whole core set, and host versions must
# resolve to exactly one of verified / incompatible / untested
. (Join-Path $root 'plugin-manifest/lib/lock.ps1')
. (Join-Path $root 'plugin-manifest/lib/host-compat.ps1')
$names = @($pkgs | ForEach-Object { [string]$_.name })
$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('lock-' + [guid]::NewGuid().ToString('N') + '.json')

$full = [ordered]@{ packages = [ordered]@{} }
foreach ($n in $names) { $full.packages[$n] = '1.0.0' }
$full | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $tmp -Encoding utf8
$good = Read-LockFile $tmp
Check 'complete lock has no problems' (@(Get-LockProblems $good $names).Count -eq 0)

$partial = [ordered]@{ packages = [ordered]@{} }
for ($i = 1; $i -lt $names.Count; $i++) { $partial.packages[$names[$i]] = '1.0.0' }
$partial.packages['not-a-plugin'] = '2.0.0'
$partial.packages[$names[1]] = ''
$partial | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $tmp -Encoding utf8
$badLock = Read-LockFile $tmp
$bp = @(Get-LockProblems $badLock $names)
Check 'lock: missing entry reported' (@($bp | Where-Object { $_.Kind -eq 'missing' }).Count -eq 1)
Check 'lock: empty version reported' (@($bp | Where-Object { $_.Kind -eq 'empty' }).Count -eq 1)
Check 'lock: extra entry reported' (@($bp | Where-Object { $_.Kind -eq 'extra' }).Count -eq 1)

# a combined lock may carry optional names: the core check must tolerate them
# when they are declared, and still call an undeclared stranger an extra
$withOptional = [ordered]@{ packages = [ordered]@{} }
foreach ($n in $names) { $withOptional.packages[$n] = '1.0.0' }
$withOptional.packages['dsh-boot-suite'] = '1.0.0'
$withOptional | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $tmp -Encoding utf8
$mixLock = Read-LockFile $tmp
Check 'lock: declared optional entry tolerated' (@(Get-LockProblems $mixLock $names -AllowExtra @('dsh-boot-suite')).Count -eq 0)
Check 'lock: undeclared extra still reported' (@(Get-LockProblems $mixLock $names | Where-Object { $_.Kind -eq 'extra' }).Count -eq 1)

$arr = [ordered]@{ packages = @() }
foreach ($n in $names) { $arr.packages += [ordered]@{ name = $n; version = '1.0.0' } }
$arr.packages += [ordered]@{ name = $names[0]; version = '1.0.0' }
$arr | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $tmp -Encoding utf8
$dupLock = Read-LockFile $tmp
Check 'lock: duplicate entry reported' (@(Get-LockProblems $dupLock $names | Where-Object { $_.Kind -eq 'duplicate' }).Count -eq 1)
Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue

Check 'host compat: verified host' ((Get-HostCompat '0.2.2-rc.5').Status -eq 'verified')
Check 'host compat: known-incompatible host' ((Get-HostCompat '0.2.3-alpha.4').Status -eq 'incompatible')
Check 'host compat: unknown host is untested' ((Get-HostCompat '9.9.9').Status -eq 'untested')
Check 'host compat: empty version is untested' ((Get-HostCompat '').Status -eq 'untested')

# the gates must actually be wired into the scripts, not only into lib/
$vf = Read-Text 'plugin-manifest/verify.ps1'
Check 'verify.ps1 compares names and versions' ($vf -match 'missing packages' -and $vf -match 'version drift')
Check 'verify.ps1 supports -OptionalName' ($vf -match '\[string\[\]\]\$OptionalName')
$inf = Read-Text 'plugin-manifest/install.ps1'
Check 'install.ps1 refuses incomplete locks' ($inf -match 'does not cover the core set')
Check 'install.ps1 gates the host version' ($inf -match 'Get-HostCompat' -and $inf -match 'AllowIncompatibleHost')
Check 'install.ps1 snapshot records direct-dependency scope' ($inf -match 'locksTransitiveDependencies')
Check 'verify.ps1 checks the lock against the core set only' ($vf -match 'Get-LockProblems \$lockInfo \$core' -and $vf -match 'AllowExtra')
Check 'install.ps1 tolerates optional names in a lock' ($inf -match 'AllowExtra')
Check 'install.ps1 has an explicit -NoSnapshot switch' ($inf -match '\[switch\]\$NoSnapshot')
Write-Host ''
if ($script:fail) { Write-Host ('RESULT: FAIL ({0})' -f $script:fail); exit 1 }
Write-Host 'RESULT: OK'
exit 0
