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
Check 'every optional risk is none|high' (@($opt | Where-Object { $_.risk -notin @('none', 'high') }).Count -eq 0)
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
$tracked = & git -C $root ls-files
$bad = @()
foreach ($rel in $tracked) {
  if ($rel -match '\.(png|jpg|jpeg|gif|webp|pdf|docx|xlsx|pptx|whl|msi|exe)$') { continue }
  $t = Read-Text $rel
  if ($null -eq $t) { continue }
  if ($t -match 'C:\\Users\\[^\\\r\n]+' -or $t -match 'D:\\software') { $bad += ($rel + ' (absolute user path)') }
  if ($t -match 'sk-[A-Za-z0-9]{20,}') { $bad += ($rel + ' (api key)') }
}
Check 'no absolute user paths / api keys in tracked files' ($bad.Count -eq 0) ($bad -join '; ')

Write-Host ''
if ($script:fail) { Write-Host ('RESULT: FAIL ({0})' -f $script:fail); exit 1 }
Write-Host 'RESULT: OK'
exit 0
