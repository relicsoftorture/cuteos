# CuteOS 3.46.3: pause Windows Update for about 100 years (36500 days).
# Writes the same values the Settings app writes when you pause updates (HKLM\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings).
# Belt and braces: CuteOS already disables the update services and policies. Undo: delete the Pause* values in that key.
$ErrorActionPreference = 'SilentlyContinue'
$path  = 'HKLM:\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings'
$days  = 36500
$now   = (Get-Date).ToUniversalTime()
$start = $now.ToString('yyyy-MM-ddTHH:mm:ssZ')
$end   = $now.AddDays($days).ToString('yyyy-MM-ddTHH:mm:ssZ')
$log   = Join-Path $env:ProgramData 'PUPPYOS\pause-updates.log'
New-Item -ItemType Directory -Path (Split-Path $log) -Force | Out-Null
New-Item -Path $path -Force | Out-Null
Set-ItemProperty -Path $path -Name 'FlightSettingsMaxPauseDays' -Value $days -Type DWord
foreach ($n in 'PauseFeatureUpdates', 'PauseQualityUpdates') {
    Set-ItemProperty -Path $path -Name ($n + 'StartTime') -Value $start -Type String
    Set-ItemProperty -Path $path -Name ($n + 'EndTime')   -Value $end   -Type String
}
Set-ItemProperty -Path $path -Name 'PauseUpdatesStartTime'  -Value $start -Type String
Set-ItemProperty -Path $path -Name 'PauseUpdatesExpiryTime' -Value $end   -Type String
$got = (Get-ItemProperty -Path $path -Name PauseUpdatesExpiryTime).PauseUpdatesExpiryTime
Add-Content -Path $log -Value ("{0} paused until {1} (read back: {2})" -f (Get-Date -Format s), $end, $got)
