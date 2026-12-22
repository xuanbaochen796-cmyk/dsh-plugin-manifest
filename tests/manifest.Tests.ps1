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

Check 'host compat: verified hosts' ((Get-HostCompat '0.2.2-rc.5').Status -eq 'verified' -and (Get-HostCompat '0.3.0-rc.2').Status -eq 'verified' -and (Get-HostCompat '0.3.0-rc.4').Status -eq 'verified')
Check 'host compat: known-incompatible host' ((Get-HostCompat '0.2.3-alpha.4').Status -eq 'incompatible')
Check 'host compat: rc.3 blocked by dsh-ops and schemastery' ((Get-HostCompat '0.3.0-rc.3').Status -eq 'incompatible' -and (Get-HostCompat '0.3.0-rc.3').Reason -match 'dsh-ops' -and (Get-HostCompat '0.3.0-rc.3').Reason -match 'schemastery')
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
. (Join-Path $root 'plugin-manifest/lib/selection.ps1')

# optional selection helper: names override include-all, unknown names throw
$selAll = @('dsh-a', 'dsh-b', 'dsh-c' | ForEach-Object { [pscustomobject]@{ name = $_; ids = @($_) } })
Check 'selection: no switches selects nothing' (@(Resolve-OptionalSelection -All $selAll).Count -eq 0)
$selInc = @(Resolve-OptionalSelection -All $selAll -IncludeAll)
$selIncNames = @($selInc | ForEach-Object { $_.name })
Check 'selection: -IncludeAll selects all' ($selInc.Count -eq 3 -and ($selIncNames -contains 'dsh-a') -and ($selIncNames -contains 'dsh-c'))
$selOne = @(Resolve-OptionalSelection -All $selAll -Names @('dsh-b'))
Check 'selection: -Names selects the named package' ((@($selOne | ForEach-Object { $_.name }) -join ',') -eq 'dsh-b')
$selOverride = @(Resolve-OptionalSelection -All $selAll -IncludeAll -Names @('dsh-b'))
Check 'selection: -Names overrides -IncludeAll' ((@($selOverride | ForEach-Object { $_.name }) -join ',') -eq 'dsh-b' -and $selOverride[0].ids[0] -eq 'dsh-b')
$selErr = ''
try { [void](Resolve-OptionalSelection -All $selAll -Names @('not-optional')) } catch { $selErr = [string]$_.Exception.Message }
Check 'selection: unknown name throws a clear error' ($selErr -match 'unknown optional package')

# plugin list parser: scoped/unscoped names, tree glyph lines, empty output
$list = @('├── @scope/pkg@1.2.3', '└── plain@0.4.0', 'not a package line') -join [Environment]::NewLine
$parsed = ConvertFrom-PluginList $list
Check 'list parser: two packages parsed' ($parsed.Count -eq 2)
Check 'list parser: scoped name/version split at last @' ($parsed['@scope/pkg'] -eq '1.2.3')
Check 'list parser: unscoped name/version split' ($parsed['plain'] -eq '0.4.0')
Check 'list parser: empty text yields zero packages' ((ConvertFrom-PluginList '').Count -eq 0)

# strict host version extraction from CLI banner
Check 'version token: bare prerelease' ((Get-DshVersionToken '0.2.2-rc.5') -eq '0.2.2-rc.5')
Check 'version token: embedded prerelease' ((Get-DshVersionToken 'dsh 0.2.2-rc.5 (build)') -eq '0.2.2-rc.5')
Check 'version token: leading v and build metadata' ((Get-DshVersionToken 'v1.2.3+build.5') -eq '1.2.3+build.5')
Check 'version token: empty input' ((Get-DshVersionToken '') -eq '')
Check 'version token: text without a version' ((Get-DshVersionToken 'no version') -eq '')

$coreNames = @($pkgs | ForEach-Object { [string]$_.name })
$optNames = @($opt | ForEach-Object { [string]$_.name })
Check '插件名单.md order == manifest order' (($names -join ',') -eq ($coreNames -join ','))
$rowLines = @(Get-Content -LiteralPath (Join-Path $root 'README.md') | Where-Object { $_ -match '^\|\s*\d+\s*\|' })
$rowOk = ($rowLines.Count -eq $coreNames.Count)
for ($i = 0; $i -lt [Math]::Min($rowLines.Count, $coreNames.Count); $i++) {
  if ($rowLines[$i] -notmatch [regex]::Escape($coreNames[$i])) { $rowOk = $false }
}
Check 'README plugin table matches manifest order' $rowOk

Check 'verify.ps1 uses selection and list parser' ($vf -match 'Resolve-OptionalSelection' -and $vf -match 'ConvertFrom-PluginList' -and $vf -match 'listParseOk')
Check 'verify.ps1 rejects an empty plugin list' ($vf -match 'zero packages')
Check 'verify.ps1 decodes native CLI output as UTF-8' ($vf -match '\[Console\]::OutputEncoding\s*=\s*\[System\.Text\.UTF8Encoding\]::new\(\$false\)')
Check 'install.ps1 extracts the version token strictly' ($inf -match 'Get-DshVersionToken')

# Current verified version set recorded on 0.3.0-rc.4. This was a real
# verify.ps1 -TwinProfile -BootProbe run against the existing installed desktop
# set (node_modules reused via junction), not a fresh or clean-room install.
$blPath = Join-Path $root 'configs/install-snapshot.baseline.json'
$bl = $null
if (Test-Path -LiteralPath $blPath) { $bl = Get-Content -LiteralPath $blPath -Raw | ConvertFrom-Json }
Check 'baseline: current file exists and records rc.4 twin verification' ($null -ne $bl -and [int]$bl.schemaVersion -eq 1 -and [string]$bl.host.dshVersion -eq '0.3.0-rc.4' -and [string]$bl.host.platform -and [string]$bl.host.shell -and [string]$bl.host.profile -match 'desktop' -and [string]$bl.verifiedAt -eq '2026-12-22' -and [string]$bl.source -match 'verify\.ps1' -and [string]$bl.source -match '-TwinProfile' -and [string]$bl.source -match 'not a fresh install')
Check 'baseline: current host version is an actually verified host' ((Get-HostCompat ([string]$bl.host.dshVersion)).Status -eq 'verified' -and [string]$bl.host.dshVersion -eq '0.3.0-rc.4')
$blPkgNames = @($bl.packages.PSObject.Properties.Name)
$blOptNames = @($bl.optionalPackages.PSObject.Properties.Name)
$installedOptional = @('dsh-boot-suite', 'dsh-purge-community')
$blCurrentNames = @($coreNames + $installedOptional)
$blMissing = @($blCurrentNames | Where-Object { $blPkgNames -notcontains $_ })
$blExtra = @($blPkgNames | Where-Object { $blCurrentNames -notcontains $_ })
Check 'baseline: current packages are exactly the 19 core plus the 2 installed optional packages' ($blPkgNames.Count -eq 21 -and $blMissing.Count -eq 0 -and $blExtra.Count -eq 0) (($blMissing + $blExtra) -join ',')
Check 'baseline: current optionalPackages are exactly boot-suite and purge' (($blOptNames -join ',') -eq ($installedOptional -join ',') -and -not ($blOptNames -contains '@copylee/dsh-computer-use')) ($blOptNames -join ',')
$blBadVer = @()
foreach ($n in $blPkgNames) {
  $v = [string]$bl.packages.PSObject.Properties[$n].Value
  if ($v -notmatch '^[0-9]+\.[0-9]+\.[0-9]+(?:-[0-9A-Za-z.-]+)?$') { $blBadVer += ($n + '=' + $v) }
}
Check 'baseline: current versions are semver-like' ($blBadVer.Count -eq 0) ($blBadVer -join ',')
$blBadOpt = @()
foreach ($n in $blOptNames) {
  $a = [string]$bl.optionalPackages.PSObject.Properties[$n].Value
  $c = [string]$bl.packages.PSObject.Properties[$n].Value
  if ($a -ne $c) { $blBadOpt += $n }
}
Check 'baseline: current optionalPackages agree with packages' ($blBadOpt.Count -eq 0) ($blBadOpt -join ',')
$blLock = Read-LockFile $blPath
Check 'baseline: current file works as a lock for all 19 core packages' (@(Get-LockProblems $blLock $coreNames -AllowExtra $optNames).Count -eq 0)

# Archived rc.2 two-stage install verification, retained verbatim as history.
$arcPath = Join-Path $root 'configs/install-snapshot.baseline-2026-12-16.json'
$arc = $null
if (Test-Path -LiteralPath $arcPath) { $arc = Get-Content -LiteralPath $arcPath -Raw | ConvertFrom-Json }
Check 'baseline archive: rc.2 file exists with original host/date/source' ($null -ne $arc -and [int]$arc.schemaVersion -eq 1 -and [string]$arc.host.dshVersion -eq '0.3.0-rc.2' -and [string]$arc.host.platform -and [string]$arc.host.shell -and [string]$arc.host.profile -and [string]$arc.verifiedAt -eq '2026-12-16' -and [string]$arc.source -match 'Two real-machine stages')
Check 'baseline archive: rc.2 remains a known historical verified host' ((Get-HostCompat ([string]$arc.host.dshVersion)).Status -eq 'verified')
$arcPkgNames = @($arc.packages.PSObject.Properties.Name)
$arcOptNames = @($arc.optionalPackages.PSObject.Properties.Name)
$arcHistoricalNames = @(($coreNames + $optNames) | Where-Object { $_ -ne 'dsh-skydive' })
$arcMissing = @($arcHistoricalNames | Where-Object { $arcPkgNames -notcontains $_ })
$arcExtra = @($arcPkgNames | Where-Object { $arcHistoricalNames -notcontains $_ })
Check 'baseline archive: original 21 packages cover the historical set exactly (no skydive)' ($arcPkgNames.Count -eq 21 -and $arcMissing.Count -eq 0 -and $arcExtra.Count -eq 0) (($arcMissing + $arcExtra) -join ',')
Check 'baseline archive: historical rc.2 versions were not overwritten' ([string]$arc.packages.'dsh-ops' -eq '0.5.8' -and [string]$arc.packages.'dsh-boot-suite' -eq '2.16.18' -and [string]$arc.packages.'dsh-purge-community' -eq '1.8.9' -and [string]$arc.packages.'@copylee/dsh-computer-use' -eq '1.2.5' -and $null -eq $arc.packages.PSObject.Properties['dsh-skydive'])
$arcBadOpt = @()
foreach ($n in $arcOptNames) {
  $a = [string]$arc.optionalPackages.PSObject.Properties[$n].Value
  $c = [string]$arc.packages.PSObject.Properties[$n].Value
  if ($a -ne $c) { $arcBadOpt += $n }
}
Check 'baseline archive: historical optionalPackages agree with packages' ($arcOptNames.Count -eq 3 -and $arcBadOpt.Count -eq 0) ($arcBadOpt -join ',')
$arcLock = Read-LockFile $arcPath
Check 'baseline archive: works as a lock for its historical verified set only' (@(Get-LockProblems $arcLock $arcHistoricalNames -AllowExtra $optNames).Count -eq 0)

# permission audit: complete fields, enum values, boolean flag, evidence for each package
$pa = $m.permissionAudit
Check 'permissionAudit: method and limits recorded' ($null -ne $pa -and [string]$pa.method -match 'static source scan' -and [string]$pa.limits)
$iv = $pa.installVerification
Check 'permissionAudit: 0.3.0-rc.4 installed-set verification recorded separately' ($null -ne $iv -and [string]$iv.host -eq '0.3.0-rc.4' -and [string]$iv.date -eq '2026-12-22' -and [string]$iv.result -match '21 installed packages' -and [string]$iv.result -match '37 ids' -and [string]$iv.scope -match 'not a fresh install' -and [string]$iv.scope -match 'not a runtime permission sandbox' -and [string]$pa.method -notmatch 'install verified')
$labErr = @()
foreach ($k in @('fs', 'net', 'exec', 'credentials', 'modifiesHost')) {
  if (-not $pa.labels.PSObject.Properties[$k] -or -not [string]$pa.labels.PSObject.Properties[$k].Value) { $labErr += $k }
}
Check 'permissionAudit: five label definitions present' ($labErr.Count -eq 0) ($labErr -join ',')
$enums = @{
  fs = @('workspace', 'dsh-home', 'home', 'temp', 'none')
  net = @('outbound', 'loopback', 'none')
  exec = @('process-spawn', 'shell', 'none')
  credentials = @('host-llm', 'host-store', 'plugin-config', 'env', 'credential-files', 'none')
}
$permErr = @()
foreach ($p in $pkgs) {
  if (-not $p.permissions) { $permErr += ($p.name + ': missing'); continue }
  $pm = $p.permissions
  foreach ($k in $enums.Keys) {
    if (-not $pm.PSObject.Properties[$k]) { $permErr += ($p.name + ':' + $k + ' missing'); continue }
    $vals = @($pm.PSObject.Properties[$k].Value)
    if ($vals.Count -lt 1) { $permErr += ($p.name + ':' + $k + ' empty') }
    foreach ($v in $vals) { if ($enums[$k] -notcontains $v) { $permErr += ($p.name + ':' + $k + '=' + $v) } }
  }
  if (-not ($pm.modifiesHost -is [bool])) { $permErr += ($p.name + ': modifiesHost not bool') }
  if (-not [string]$pm.evidence) { $permErr += ($p.name + ': evidence missing') }
}
Check 'permissions: every package is complete and within enum' ($permErr.Count -eq 0) ($permErr -join '; ')
$whalePkg = @($pkgs | Where-Object { $_.name -eq 'dsh-whale-widget' })[0]
Check 'permissions: whale widget records the npm-view shell call' ($whalePkg.permissions.exec -contains 'shell')
$hostWriters = @($pkgs | Where-Object { $_.permissions.modifiesHost -eq $true } | ForEach-Object { $_.name })
Check 'permissions: dshmarket and dsh-ops are flagged as host writers' (($hostWriters -contains 'dshmarket') -and ($hostWriters -contains 'dsh-ops'))

# Security review scope and evidence: new core plugins are not exempt, and skydive has its own record.
$sec = Read-Text 'docs/OPTIONAL_PLUGIN_SECURITY.md'
$contrib = Read-Text 'CONTRIBUTING.md'
Check 'security policy: core and optional new plugins both require an independent record' ($contrib -match '无论进入核心还是可选' -and $sec -match '无论进入核心还是可选' -and $sec -match '进入核心不免审')
Check 'security policy: legacy core review debt is disclosed, not papered over' ($sec -match '历史范围说明' -and $sec -match '历史欠账' -and $sec -match '不补写未做过的结论')
$sdStart = $sec.IndexOf('## 4. ' + [char]96 + 'dsh-skydive' + [char]96)
$sdEnd = $sec.IndexOf('## 复审历史', $sdStart)
$sdSection = if ($sdStart -ge 0 -and $sdEnd -gt $sdStart) { $sec.Substring($sdStart, $sdEnd - $sdStart) } else { '' }
Check 'security record: skydive has its own section (not an aggregate conclusion)' ($sdStart -ge 0 -and $sdSection -match 'dsh-skydive@0\.3\.0' -and $sdSection -match '有限通过（Conditional）' -and $sdSection -match '置信度：中低')
Check 'security record: skydive states scope, license and no full audit' ($sdSection -match '19 个代码文件（17 个 JS＋2 个 Swift）' -and $sdSection -match '未逐行完成全包安全审计' -and $sdSection -match '许可证.*未确认' -and $sdSection -match '仅供研究与学习')
Check 'security record: skydive records inherited model/desktop data paths' ($sdSection -match '窗口文本' -and $sdSection -match '宿主 CUA' -and $sdSection -match '宿主 LLM' -and $sdSection -match 'macOS' -and $sdSection -match '语音默认关')
$sdPkg = @($pkgs | Where-Object { $_.name -eq 'dsh-skydive' })[0]
Check 'permissions: skydive evidence corrects source count and records host-CUA limits' ([string]$sdPkg.permissions.evidence -match '17 JS \+ 2 Swift' -and [string]$sdPkg.permissions.evidence -notmatch '24 JS' -and [string]$sdPkg.permissions.evidence -match 'inherited indirectly from host CUA')

Write-Host ''
if ($script:fail) { Write-Host ('RESULT: FAIL ({0})' -f $script:fail); exit 1 }
Write-Host 'RESULT: OK'
exit 0
