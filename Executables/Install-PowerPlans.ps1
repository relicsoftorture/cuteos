# Install and activate YURI.
$shared = Join-Path $PSScriptRoot 'PUPPYTOOL\CuteOS-PowerPlans.ps1'
if (-not (Test-Path -LiteralPath $shared)) { Write-Host "missing $shared"; exit 1 }
& $shared -Force -Activate low
exit $LASTEXITCODE
