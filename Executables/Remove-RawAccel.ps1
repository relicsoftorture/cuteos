# Remove-RawAccel.ps1 - remove Raw Accel remnants from older PUPPYOS installs.
$ErrorActionPreference = 'SilentlyContinue'

# Stop the application and its curve writer before removing files.
Get-Process -Name 'rawaccel','writer' -ErrorAction SilentlyContinue | Stop-Process -Force
$task = Get-ScheduledTask -TaskName 'PUPPYOS Raw Accel' -ErrorAction SilentlyContinue
if ($task) { Unregister-ScheduledTask -TaskName 'PUPPYOS Raw Accel' -Confirm:$false }

# Remove the kernel driver service and its on-disk driver.
& sc.exe stop rawaccel | Out-Null
Start-Sleep -Milliseconds 500
& sc.exe delete rawaccel | Out-Null
$driver = Join-Path $env:SystemRoot 'System32\drivers\rawaccel.sys'
if (Test-Path $driver) { Remove-Item -LiteralPath $driver -Force }

# Remove application, stored curves, logon helper and shortcuts.
$paths = @(
    (Join-Path $env:ProgramFiles 'RawAccel'),
    (Join-Path $env:ProgramData 'PUPPYOS\rawaccel-settings.json'),
    (Join-Path $env:ProgramData 'PUPPYOS\rawaccel.log'),
    (Join-Path $env:ProgramData 'PUPPYOS\rawaccel-apply.log'),
    (Join-Path $env:ProgramData 'PUPPYOS\Apply-RawAccel.ps1'),
    (Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\Raw Accel.lnk'),
    (Join-Path $env:PUBLIC 'Desktop\PUPPYOS Manual\RawAccel')
)
foreach ($path in $paths) {
    if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Recurse -Force }
}
