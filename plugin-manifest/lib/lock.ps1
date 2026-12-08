# lock.ps1 - read a lock file and prove it covers the whole core set
# why strict: a missing entry used to fall back to "latest" without a word, so a
# "locked" install could silently change versions. A lock that does not cover every
# package is not a lock, it is a suggestion.

function Read-LockFile([string]$Path) {
  if (-not (Test-Path -LiteralPath $Path)) { throw "lock file not found: $Path" }
  $raw = Get-Content -LiteralPath $Path -Raw
  $o = $raw | ConvertFrom-Json
  $map = [ordered]@{}
  $dupes = @()
  if ($null -ne $o.packages) {
    if ($o.packages -is [System.Array]) {
      foreach ($e in $o.packages) {
        if (-not $e.name) { continue }
        $n = [string]$e.name
        if ($map.Contains($n)) { $dupes += $n }
        $map[$n] = [string]$e.version
      }
    } else {
      foreach ($kv in $o.packages.PSObject.Properties) { $map[$kv.Name] = [string]$kv.Value }
    }
  }
  [pscustomobject]@{ Map = $map; Duplicates = @($dupes); Source = $Path }
}

# returns one object per problem: Kind = duplicate | missing | empty | extra
# AllowExtra: names that may legitimately sit in the file without being part of
# this set (optional plugins). Without it a combined lock file is reported as
# "extra", which is how core-only and core+optional locks used to disagree.
function Get-LockProblems($Lock, [string[]]$Packages, [string[]]$AllowExtra = @()) {
  $problems = @()
  foreach ($n in $Lock.Duplicates) {
    $problems += [pscustomobject]@{ Kind = "duplicate"; Name = $n; Message = ("duplicate entry: {0}" -f $n) }
  }
  foreach ($p in $Packages) {
    if (-not $Lock.Map.Contains($p)) {
      $problems += [pscustomobject]@{ Kind = "missing"; Name = $p; Message = ("not pinned: {0}" -f $p) }
      continue
    }
    if (-not ([string]$Lock.Map[$p]).Trim()) {
      $problems += [pscustomobject]@{ Kind = "empty"; Name = $p; Message = ("empty version: {0}" -f $p) }
    }
  }
  foreach ($k in $Lock.Map.Keys) {
    if (($Packages -notcontains $k) -and ($AllowExtra -notcontains $k)) {
      $problems += [pscustomobject]@{ Kind = "extra"; Name = $k; Message = ("not part of the core set: {0}" -f $k) }
    }
  }
  return $problems
}
