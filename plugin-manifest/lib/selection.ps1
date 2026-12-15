# selection.ps1 - pure helpers for optional package selection and plugin list parsing
# dot-sourced by verify.ps1 and exercised by tests/manifest.Tests.ps1

function Resolve-OptionalSelection {
  param(
    [object[]]$All = @(),
    [switch]$IncludeAll,
    [string[]]$Names = @()
  )
  $items = @($All | Where-Object { $_ })
  $known = @($items | ForEach-Object { [string]$_.name })
  if ($Names -and $Names.Count -gt 0) {
    $unknown = @($Names | Where-Object { $known -notcontains $_ })
    if ($unknown.Count) {
      throw ('unknown optional package(s): ' + ($unknown -join ', ') + '   known: ' + ($known -join ', '))
    }
    return @($items | Where-Object { $Names -contains [string]$_.name })
  }
  if ($IncludeAll) { return $items }
  return @()
}

function ConvertFrom-PluginList {
  param([string]$Text = '')
  $installed = [ordered]@{}
  if (-not $Text) { return ,$installed }
  foreach ($line in ($Text -split "\r?\n")) {
    if ($line -notmatch '^\s*[├└]──\s+(.+)$') { continue }
    $body = $Matches[1].Trim()
    $at = $body.LastIndexOf('@')
    if ($at -le 0) { continue }
    $name = $body.Substring(0, $at).Trim()
    $version = $body.Substring($at + 1).Trim()
    if (-not $name -or -not $version) { continue }
    $installed[$name] = $version
  }
  return ,$installed
}
