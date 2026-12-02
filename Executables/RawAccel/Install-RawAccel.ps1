<#
    Install-RawAccel.ps1 - PUPPYOS

    Installs Raw Accel 1.7.1 (official release, RawAccelOfficial/rawaccel on GitHub) with your curve,
    and applies the curve at every logon.

      Zip:  RawAccel_v1.7.1.zip, bundled, from
            https://github.com/RawAccelOfficial/rawaccel/releases/download/v1.7.1/RawAccel_v1.7.1.zip
            SHA-256 770fe3ae0919ca3c4d412f58c985eb27f5434decad809f7e8206de4e8852eec4
            Nothing is installed unless the bundled zip matches.
      Goes to C:\Program Files\RawAccel. The driver (rawaccel.sys, signed) is installed with the
      official installer.exe and becomes active after the next reboot.

    Curve (settings.json, from the user's curve-lab winner, 3.18.5): Synchronous, Gain ON, sens 0.77,
      sens 0.867 (Output DPI 867), motivity 1.188, sync speed 4, gamma 0.784, smooth 0.8 (curve D = curve C shape rescaled to 0.73x-1.03x, 3.18.9). Alternatives (A gamma 1.6, B gamma 1.2, old sync 2) in
      PUPPYOS Manual\RawAccel\Alternatives - Use-Curve.bat switches between them.
      Device: DPI 0, polling rate 0 - this settings.json is the user's own original file, copied
      unchanged (3.18.4). The GUI can't type 0, but it loads and uses 0 from the file; setting DPI
      2400 / 4000 Hz changes the curve. Mouse DPI 2400 / 4000 Hz are set in the mouse software.
      Reference screenshot: PUPPYOS Manual\RawAccel.

    Every logon: scheduled task "PUPPYOS Raw Accel" (all users, highest, 5 s after logon) runs
    C:\ProgramData\PUPPYOS\Apply-RawAccel.ps1 hidden: waits for the driver, runs writer.exe
    settings.json and logs it to rawaccel-apply.log (the driver forgets the curve on reboot).
    3.18.1: replaces the old Startup-folder shortcut, which did not run reliably. Open "Raw Accel" from the
    Start menu to look at the graph or tune it; the GUI saves to the same settings.json.

    Log: C:\ProgramData\PUPPYOS\rawaccel.log
#>
$ErrorActionPreference = 'Continue'
$Root = Join-Path $env:ProgramData 'PUPPYOS'
if (-not (Test-Path $Root)) { New-Item -ItemType Directory -Path $Root -Force | Out-Null }
$LogPath = Join-Path $Root 'rawaccel.log'
function Log([string]$m) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
    Write-Host $line
    try { Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8 } catch { }
}
Log '===== Install-RawAccel ====='

$zip  = Join-Path $PSScriptRoot 'RawAccel_v1.7.1.zip'
$cfg  = Join-Path $PSScriptRoot 'settings.json'
$sha  = '770fe3ae0919ca3c4d412f58c985eb27f5434decad809f7e8206de4e8852eec4'
$dest = Join-Path $env:ProgramFiles 'RawAccel'

if (-not (Test-Path $zip)) { Log "missing $zip"; exit 0 }
$h = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLower()
if ($h -ne $sha) { Log "SHA-256 MISMATCH ($h) - not installing"; exit 0 }
Log 'zip SHA-256 verified'

# ---------------------------------------------------------------- files
$tmp = Join-Path $env:TEMP ('rawaccel-' + [guid]::NewGuid().ToString('N'))
try {
    Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force -ErrorAction Stop
    New-Item -ItemType Directory -Path $dest -Force | Out-Null
    Copy-Item -Path (Join-Path $tmp 'RawAccel\*') -Destination $dest -Recurse -Force -ErrorAction Stop
    Copy-Item -LiteralPath $cfg -Destination (Join-Path $dest 'settings.json') -Force -ErrorAction Stop
    Copy-Item -LiteralPath $cfg -Destination (Join-Path $Root 'rawaccel-settings.json') -Force -ErrorAction Stop   # master copy, restored at every logon
    Get-ChildItem -LiteralPath $dest -Recurse -File | Unblock-File -ErrorAction SilentlyContinue
    Log "files in $dest"
} catch { Log ('copy failed: ' + $_.Exception.Message); exit 0 }
finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
try {
    $sig = Get-AuthenticodeSignature -LiteralPath (Join-Path $dest 'driver\rawaccel.sys')
    Log ("rawaccel.sys signature: {0} | {1}" -f $sig.Status, $sig.SignerCertificate.Subject)
} catch { }

# ---------------------------------------------------------------- driver
# installer.exe ends with "Press any key", so it is stopped once the install is confirmed.
$p = Start-Process -FilePath (Join-Path $dest 'installer.exe') -WorkingDirectory $dest -PassThru -WindowStyle Hidden
$filterKey = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e96f-e325-11ce-bfc1-08002be10318}'
$ok = $false
for ($i = 0; $i -lt 30; $i++) {
    Start-Sleep -Seconds 1
    $filters = @((Get-ItemProperty -Path $filterKey -Name UpperFilters -ErrorAction SilentlyContinue).UpperFilters)
    if (($filters -contains 'rawaccel') -and (Get-Service rawaccel -ErrorAction SilentlyContinue) -and
        (Test-Path (Join-Path $env:SystemRoot 'System32\drivers\rawaccel.sys'))) { $ok = $true; break }
}
if (-not $p.HasExited) { $p | Stop-Process -Force -ErrorAction SilentlyContinue }
if ($ok) { Log ('driver installed (mouse UpperFilters: {0}) - active after reboot' -f ($filters -join ', ')) }
else { Log 'driver install NOT confirmed - run installer.exe in C:\Program Files\RawAccel by hand' }

# ---------------------------------------------------------------- logon apply + Start menu
try {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'Apply-RawAccel.ps1') -Destination (Join-Path $Root 'Apply-RawAccel.ps1') -Force
    $startup = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\StartUp'
    foreach ($old in 'Raw Accel.lnk', 'writer.lnk', 'rawaccel.lnk') {
        foreach ($d in $startup, (Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Startup')) {
            $f = Join-Path $d $old; if (Test-Path $f) { Remove-Item -LiteralPath $f -Force }
        }
    }
    $act = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}"' -f (Join-Path $Root 'Apply-RawAccel.ps1'))
    $trg = New-ScheduledTaskTrigger -AtLogOn; $trg.Delay = 'PT5S'
    $prn = New-ScheduledTaskPrincipal -GroupId 'S-1-5-32-545' -RunLevel Highest
    $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5) -MultipleInstances IgnoreNew
    Register-ScheduledTask -TaskName 'PUPPYOS Raw Accel' -Action $act -Trigger $trg -Principal $prn -Settings $set -Force | Out-Null
    Log 'scheduled task "PUPPYOS Raw Accel" (logon, highest) created; old Startup shortcut removed'
    $w = New-Object -ComObject WScript.Shell
    $m = $w.CreateShortcut((Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\Raw Accel.lnk'))
    $m.TargetPath = Join-Path $dest 'rawaccel.exe'; $m.WorkingDirectory = $dest; $m.Save()
} catch { Log ('logon task / shortcut failed: ' + $_.Exception.Message) }

# If the driver is already running (re-run on an installed PC), apply the curve now.
if ((Get-Service rawaccel -ErrorAction SilentlyContinue).Status -eq 'Running' -and $env:USERNAME -notlike '*$') {
    Start-Process -FilePath (Join-Path $dest 'writer.exe') -ArgumentList ('"' + (Join-Path $dest 'settings.json') + '"') -WorkingDirectory $dest -Wait
    Log 'driver already running - curve applied now'
}
Log 'done.'
exit 0
