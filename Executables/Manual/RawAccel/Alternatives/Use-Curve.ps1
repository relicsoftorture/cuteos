# Switches Raw Accel to one of the curves in this folder and applies it now (and at every logon).
$files = Get-ChildItem $PSScriptRoot -Filter 'curve-*.json' | Sort-Object Name
Write-Host 'Raw Accel curves:'; $i = 1; foreach ($f in $files) { Write-Host ("  {0}. {1}" -f $i, $f.BaseName); $i++ }
$n = Read-Host 'Number'
$pick = $files[[int]$n - 1]; if (-not $pick) { Write-Host 'No such number.'; Read-Host 'Enter to close' | Out-Null; exit }
Get-Process rawaccel -ErrorAction SilentlyContinue | Stop-Process -Force
Copy-Item $pick.FullName (Join-Path $env:ProgramFiles 'RawAccel\settings.json') -Force
Copy-Item $pick.FullName (Join-Path $env:ProgramData 'PUPPYOS\rawaccel-settings.json') -Force   # stays after reboot
& (Join-Path $env:ProgramData 'PUPPYOS\Apply-RawAccel.ps1')
Write-Host ("Active: {0}" -f $pick.BaseName); Get-Content (Join-Path $env:ProgramData 'PUPPYOS\rawaccel-apply.log') -Tail 1
Read-Host 'Enter to close' | Out-Null
