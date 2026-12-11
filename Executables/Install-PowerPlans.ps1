<#
    Install-PowerPlans.ps1 - CuteOS
    Creates BOTH CuteOS power plans (Low Latency + Desktop) and makes Desktop the default; CuteTool
    switches to Low Latency while a game runs. 3.40.51: the work is done by the shared
    PUPPYTOOL\CuteOS-PowerPlans.ps1 (also run by the CuteTool installer and at every CuteTool start),
    which never stops halfway - before, one failing step could leave only Low Latency behind.
    Uses the plan files shipped here (CuteOS_Low_Latency.pow, CuteOS-LowLatency-Settings.cmd).
    Log: C:\ProgramData\PUPPYOS\powerplans.log
#>
$shared = Join-Path $PSScriptRoot 'PUPPYTOOL\CuteOS-PowerPlans.ps1'
if (-not (Test-Path -LiteralPath $shared)) { Write-Host "missing $shared"; exit 1 }
& $shared -Force -Activate desktop
exit $LASTEXITCODE
