# boot-probe.ps1 - evaluate a headless boot log, fail closed
# dot-sourced by verify.ps1 and exercised by tests/boot-probe.Tests.ps1
# the point of this file: a probe that did not reach a healthy 'ready' state must
# never be reported as a pass, no matter what the counters look like.

function Get-BootProbeReport {
  param(
    [string]$State = '',
    [string]$LogText = '',
    [int]$ExpectedActivation = 0,
    [int]$MaxLines = 3,
    # 'alive' | 'exited' | '' - whether the host was still running when the
    # stability window closed. A ready marker alone is a moment, not a state.
    [string]$PostReady = '',
    # 'ok' | 'fail: <reason>' | 'skipped' - result of an HTTP request to the
    # address the ready line printed. Transport errors fail; any HTTP status passes.
    [string]$Http = ''
  )

  $text = if ($null -eq $LogText) { '' } else { [string]$LogText }
  $st = if ($null -eq $State) { '' } else { [string]$State }

  $activation = ([regex]::Matches($text, 'did not activate')).Count
  $importFail = ([regex]::Matches($text, 'failed to import')).Count
  $readyMarker = ([regex]::Matches($text, 'dsh web: http')).Count
  $bundleResolve = ([regex]::Matches($text, 'cannot resolve profile bundle|skipping profile bundle')).Count
  $problems = @()

  # 1. state must be one we know, and it must be the healthy one
  if ($st -notin @('ready', 'exited', 'timeout')) {
    $problems += ('probe state is missing or unknown: ' + $(if ($st) { "'$st'" } else { '<empty>' }))
  } elseif ($st -eq 'ready') {
    if ($readyMarker -lt 1) { $problems += 'state=ready but the log has no "dsh web: http" line' }
  } elseif ($st -eq 'exited') {
    $problems += 'the host exited before it reported ready'
  } else {
    $problems += 'the host did not report ready before the timeout'
  }

  # 1b. ready is a moment: the host can print it and die inside the window
  # before the probe looks again, and that used to pass on the marker alone
  if ($st -eq 'ready') {
    if ($PostReady -eq 'exited') { $problems += 'the host exited inside the stability window after it reported ready' }
    if ($Http -like 'fail*') {
      $problems += ('http health check failed: ' + ($Http -replace '^fail:\s*', ''))
    } elseif ($PostReady -eq 'alive' -and $Http -ne 'ok') {
      $raw = if ($Http) { $Http } else { '<empty>' }
      $problems += ('http health check did not run after ready (result: ' + $raw + ')')
    }
  }

  # 2. an empty or unreadable log proves nothing
  if ($text.Trim().Length -eq 0) { $problems += 'probe log is empty or unreadable' }

  # 3. counters still have to be clean
  if ($activation -ne $ExpectedActivation) {
    $problems += ('entries that did not activate: {0} (expected {1})' -f $activation, $ExpectedActivation)
  }
  if ($importFail -gt 0) { $problems += ('import failures: {0}' -f $importFail) }
  if ($bundleResolve -gt 0) { $problems += ('unresolved profile bundles: {0}' -f $bundleResolve) }

  $failLines = @(
    $text -split "`r?`n" |
      Where-Object { $_ -match 'failed to import|did not activate|cannot resolve profile bundle|skipping profile bundle|\): Error:' } |
      Select-Object -First $MaxLines |
      ForEach-Object { $_.Trim() }
  )
  # a probe that never reached ready must show why: the last lines of the log are
  # the whole diagnosis (e.g. 'error: profile "desktop" is managed exclusively by
  # the Electron application'), and without them the failure looks unexplained.
  if ($st -ne 'ready') {
    $tail = @(
      $text -split "`r?`n" |
        Where-Object { $_.Trim().Length -gt 0 } |
        Select-Object -Last $MaxLines |
        ForEach-Object { 'log tail: ' + $_.Trim() }
    )
    $failLines = @($failLines) + $tail
  }

  [pscustomobject]@{
    State        = $st
    ReadyMarker  = $readyMarker
    Activation   = $activation
    ImportFail   = $importFail
    BundleResolve = $bundleResolve
    Passed       = ($problems.Count -eq 0)
    Problems     = $problems
    FailLines    = $failLines
  }
}
