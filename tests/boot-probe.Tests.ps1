# boot-probe.Tests.ps1 - fail-closed tests for Get-BootProbeReport
# run: pwsh -NoProfile -File tests/boot-probe.Tests.ps1     (exit 0 = all pass)
param([switch]$InjectFailure)
$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path $PSScriptRoot -Parent) 'plugin-manifest/lib/boot-probe.ps1')

$readyLog = @'
dsh: 19 plugins, 31 mount ids
dsh web: http://127.0.0.1:41234/
'@

$script:fail = 0
function Check([string]$name, $report, [bool]$expectPassed) {
  $ok = ($report.Passed -eq $expectPassed)
  if ($ok) {
    Write-Host ('  PASS  {0}' -f $name)
  } else {
    $script:fail++
    Write-Host ('  FAIL  {0}  (Passed={1}, expected {2}; problems: {3})' -f $name, $report.Passed, $expectPassed, ($report.Problems -join ' | '))
  }
}

Write-Host 'boot probe: fail-closed matrix'

# 1. healthy boot
Check 'ready + clean log' (Get-BootProbeReport -State 'ready' -LogText $readyLog) $true

# 2. timeout
Check 'timeout' (Get-BootProbeReport -State 'timeout' -LogText $readyLog) $false

# 3. process exited
Check 'exited' (Get-BootProbeReport -State 'exited' -LogText 'dsh: fatal error') $false

# 4. state missing
Check 'state missing' (Get-BootProbeReport -State '' -LogText $readyLog) $false
Check 'state null' (Get-BootProbeReport -State $null -LogText $readyLog) $false

# 5. unknown state
Check 'unknown state' (Get-BootProbeReport -State 'spawned' -LogText $readyLog) $false

# 6. empty / malformed log
Check 'empty log but state=ready' (Get-BootProbeReport -State 'ready' -LogText '') $false
Check 'whitespace log but state=ready' (Get-BootProbeReport -State 'ready' -LogText " `r`n`t ") $false
Check 'ready without the ready marker' (Get-BootProbeReport -State 'ready' -LogText 'dsh: starting') $false

# 7. activation counter abnormal
Check 'one entry did not activate' (Get-BootProbeReport -State 'ready' -LogText ($readyLog + "`ndsh: warning: 1 entry did not activate")) $false

# 8. import failure present
$importLog = $readyLog + "`ndsh: warning: 1 entry did not activate" + "`nbetter-sidebar (dsh-better-sidebar): failed to import: Error [ERR_PACKAGE_PATH_NOT_EXPORTED]"
Check 'import failure' (Get-BootProbeReport -State 'ready' -LogText $importLog) $false

# 9. probe not enabled: verify.ps1 must not apply probe rules at all
#    (the switch path is asserted in verify.ps1 itself; here we pin the helper contract)
$noProbe = Get-BootProbeReport -State 'ready' -LogText $readyLog -ExpectedActivation 0
Check 'helper stays silent when the caller does not call it' $noProbe $true

# 10. a bundle that cannot resolve is a failure even if the host reported ready
$skipLog = $readyLog + "`ndsh: skipping profile bundle 'dshmarket': Error: dsh: cannot resolve profile bundle 'dshmarket'"
Check 'ready but a bundle could not resolve' (Get-BootProbeReport -State 'ready' -LogText $skipLog) $false

# 11. a probe that never reached ready must surface the reason (log tail)
$exited = Get-BootProbeReport -State 'exited' -LogText 'error: profile "desktop" is managed exclusively by the Electron application'
$tailOk = [bool](($exited.FailLines -join ' ') -match 'log tail: error: profile')
Check 'exited: reason is surfaced as log tail' ([pscustomobject]@{ Passed = $tailOk }) $true

# 12. a healthy report stays quiet: no tail noise, no bundle counter
$healthy = Get-BootProbeReport -State 'ready' -LogText $readyLog
$quietOk = [bool](($healthy.FailLines.Count -eq 0) -and ($healthy.BundleResolve -eq 0))
Check 'ready: quiet report, bundle counter zero' ([pscustomobject]@{ Passed = $quietOk }) $true

# 13. a non-activating entry that reports a plain Error (host config drift, not an
#     import crash) must still surface its line
$errLog = $readyLog + "`ndsh: warning: 1 entry did not activate`nllm-deepseek-account (@deepseek-ai/dsh-llm-deepseek-account): Error: models is no longer configurable"
$errRep = Get-BootProbeReport -State 'ready' -LogText $errLog
$errShown = [bool](($errRep.FailLines -join ' ') -match 'llm-deepseek-account' -and -not $errRep.Passed)
Check 'entry error line is surfaced' ([pscustomobject]@{ Passed = $errShown }) $true

# 14. ready is a moment: the process died inside the stability window
Check 'ready but process died in the window' (Get-BootProbeReport -State 'ready' -LogText $readyLog -PostReady 'exited') $false

# 15. ready, process alive, but the port never answered
Check 'ready but http check failed' (Get-BootProbeReport -State 'ready' -LogText $readyLog -PostReady 'alive' -Http 'fail: connection refused') $false

# 16. ready + alive + port answers
Check 'ready + alive + http ok' (Get-BootProbeReport -State 'ready' -LogText $readyLog -PostReady 'alive' -Http 'ok') $true

# 17. ready + alive but the http layer was never checked must fail closed
Check 'ready + alive + http skipped' (Get-BootProbeReport -State 'ready' -LogText $readyLog -PostReady 'alive' -Http 'skipped') $false

# 18. regression: a failure raised in the late section must still exit 1.
#     The old script placed the gate before cases 13-17, so late failures exited 0.
if ($InjectFailure) {
  $script:fail++
  Write-Host '  INJECT  forced late failure'
} else {
  $pwshExe = (Get-Process -Id $PID).Path
  $childOut = (& $pwshExe -NoProfile -File $PSCommandPath -InjectFailure 2>&1 | Out-String)
  $childExit = $LASTEXITCODE
  $selfTestOk = ($childExit -eq 1) -and ($childOut -match 'RESULT: FAIL')
  Check 'late failure exits 1 with RESULT: FAIL' ([pscustomobject]@{ Passed = $selfTestOk; Problems = @('child run did not exit 1 with RESULT: FAIL') }) $true
}

Write-Host ''
if ($script:fail) {
  Write-Host ('RESULT: FAIL ({0} case(s))' -f $script:fail)
  exit 1
}
Write-Host 'RESULT: OK (21 assertions)'
exit 0
