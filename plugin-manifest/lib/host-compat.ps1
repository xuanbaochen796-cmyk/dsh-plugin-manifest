# host-compat.ps1 - decide whether a DSH host version is safe for this package set
# verified     = this set was installed and verify.ps1 passed on that host (see CHANGELOG for fresh-install vs existing-profile scope);
# incompatible = at least one package is known to break there (install needs -AllowIncompatibleHost);
# untested     = no data: install with a warning, then run verify.ps1 -BootProbe.

$script:VerifiedHosts = @("0.2.2-rc.5", "0.3.0-rc.2", "0.3.0-rc.4")

$script:IncompatibleHosts = [ordered]@{
  "0.2.3-alpha.4" = "dsh-better-sidebar cannot import (@deepseek-ai/dsh-session no longer exports ./surface) and dsh-ops is blocked by its engines range"
  "0.3.0-rc.3" = "dsh-ops 0.5.8 engines.dsh excludes 0.3.0-rc.3, and an rc.3 profile hoisted @deepseek-ai/schemastery 3.18.5 below the >=3.20 requirement of dsh-better-sidebar 0.35.1, dsh-univer-office 0.8.0 and dsh-rewind-plugin 0.28.0; rollback to 0.3.0-rc.2 verified on 2026-12-16"
}

function Get-HostCompat([string]$Version) {
  $v = if ($Version) { $Version.Trim() } else { "" }
  if (-not $v) {
    return [pscustomobject]@{ Version = ""; Status = "untested"; Reason = "host version could not be read" }
  }
  if ($script:IncompatibleHosts.Contains($v)) {
    return [pscustomobject]@{ Version = $v; Status = "incompatible"; Reason = [string]$script:IncompatibleHosts[$v] }
  }
  if ($script:VerifiedHosts -contains $v) {
    return [pscustomobject]@{ Version = $v; Status = "verified"; Reason = "installed set + verify passed on this host; see CHANGELOG for scope" }
  }
  return [pscustomobject]@{ Version = $v; Status = "untested"; Reason = "no verification data for this host" }
}

# Extract the first SemVer token from a CLI --version output. The CLI may wrap
# the version in a label or add build text; the compatibility gate must see the
# bare version. Returns '' when no SemVer token is present.
function Get-DshVersionToken([string]$Text) {
  if (-not $Text) { return '' }
  $m = [regex]::Match($Text, '(?<![0-9A-Za-z_.-])v?([0-9]+\.[0-9]+\.[0-9]+(?:-[0-9A-Za-z.-]+)?(?:\+[0-9A-Za-z.-]+)?)')
  if ($m.Success) { return $m.Groups[1].Value }
  return ''
}
