# Remove-RawAccel.ps1 - remove Raw Accel remnants from older PUPPYOS installs.
$ErrorActionPreference = 'SilentlyContinue'

# Stop the application and its curve writer before removing files.
Get-Process -Name 'rawaccel','writer' -ErrorAction SilentlyContinue | Stop-Process -Force
$task = Get-ScheduledTask -TaskName 'PUPPYOS Raw Accel' -ErrorAction SilentlyContinue
if ($task) { Unregister-ScheduledTask -TaskName 'PUPPYOS Raw Accel' -Confirm:$false }

# Remove Raw Accel from the mouse class filter chain while preserving other filters.
$filterKey = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e96f-e325-11ce-bfc1-08002be10318}'
$filters = @((Get-ItemProperty -Path $filterKey -Name UpperFilters -ErrorAction SilentlyContinue).UpperFilters)
$remaining = @($filters | Where-Object { $_ -and $_ -ine 'rawaccel' })
if ($remaining.Count -gt 0) {
    Set-ItemProperty -Path $filterKey -Name UpperFilters -Value $remaining -ErrorAction SilentlyContinue
} elseif ($filters -contains 'rawaccel') {
    Remove-ItemProperty -Path $filterKey -Name UpperFilters -ErrorAction SilentlyContinue
}

# Remove the kernel driver service and its on-disk driver.
& sc.exe stop rawaccel | Out-Null
Start-Sleep -Milliseconds 500
& sc.exe delete rawaccel | Out-Null
$driver = Join-Path $env:SystemRoot 'System32\drivers\rawaccel.sys'
if (Test-Path $driver) { Remove-Item -LiteralPath $driver -Force }

# Remove application, stored curves, logon helper and every shortcut created by the installer.
$startupDirs = @(
    (Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\StartUp'),
    (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Startup')
)
foreach ($dir in $startupDirs) {
    foreach ($name in 'Raw Accel.lnk', 'writer.lnk', 'rawaccel.lnk') {
        $shortcut = Join-Path $dir $name
        if (Test-Path $shortcut) { Remove-Item -LiteralPath $shortcut -Force }
    }
}
$paths = @(
    (Join-Path $env:ProgramFiles 'RawAccel'),
    (Join-Path $env:ProgramData 'PUPPYOS\rawaccel-settings.json'),
    (Join-Path $env:ProgramData 'PUPPYOS\rawaccel.log'),
    (Join-Path $env:ProgramData 'PUPPYOS\rawaccel-apply.log'),
    (Join-Path $env:ProgramData 'PUPPYOS\Apply-RawAccel.ps1'),
    (Join-Path $env:ProgramData 'PUPPYOS\PUPPYTOOL\PUPPYOS-AimTuner.exe'),
    (Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\Raw Accel.lnk'),
    (Join-Path $env:PUBLIC 'Desktop\PUPPYOS Manual\RawAccel')
)
foreach ($path in $paths) {
    if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Recurse -Force }
}
