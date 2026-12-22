<#
    Disable-Logging.ps1 - last step of the CuteOS playbook (3.44.0). Switches off what Windows writes about itself:
      1. every Windows event channel that is on (Application, System, Operational, Admin ...), except Defender's
      2. every ETW autologger (boot-time trace sessions), not only the ones CuteOS already listed
      3. all audit policy categories (the Security log stops filling)
      4. clears the logs once so nothing from the install stays behind
    Windows keeps running the Event Log service itself: it is protected and many services depend on it, so
    it is NOT disabled. With the channels off it has nothing to write.
    Not covered (Windows does not allow it): CBS.log / DISM logs under C:\Windows\Logs, setup logs, and what
    third-party programs write into their own files. Nothing here touches a game or anti-cheat process.
    Undo: Restore-Logging.ps1 (reads the originals saved by Backup-Services.ps1). Log: C:\ProgramData\PUPPYOS\disable-logging.log
    Runs as TrustedInstaller in the playbook so protected channel keys can be written.
#>
param([string]$Root = (Join-Path $env:ProgramData 'PUPPYOS'))
$ErrorActionPreference = 'Continue'
$logFile = Join-Path $Root 'disable-logging.log'
New-Item -ItemType Directory -Path $Root -Force | Out-Null
function L([string]$m) { Add-Content -Path $logFile -Value ((Get-Date).ToString('s') + '  ' + $m) -Encoding UTF8 }
L '--- Disable-Logging start'

# 1. event channels
$keep = @('Microsoft-Windows-Diagnostics-Performance/Operational', 'Microsoft-Windows-Windows Defender/*', 'Microsoft-Windows-Windows Defender-*')
$off = 0; $failed = New-Object System.Collections.Generic.List[string]
$chanBase = 'SOFTWARE\Microsoft\Windows\CurrentVersion\WINEVT\Channels\'
foreach ($log in @(Get-WinEvent -ListLog * -ErrorAction SilentlyContinue | Where-Object { $_.IsEnabled })) {
    $name = $log.LogName
    $skip = $false; foreach ($k in $keep) { if ($name -like $k) { $skip = $true } }
    if ($skip) { continue }
    $done = $false
    try {
        $cfg = New-Object System.Diagnostics.Eventing.Reader.EventLogConfiguration $name
        $cfg.IsEnabled = $false; $cfg.SaveChanges(); $done = $true
    } catch { }
    if (-not $done) {
        # fall back to the registry flag Windows reads for the channel (takes effect after the restart)
        try {
            $rk = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($chanBase + $name, $true)
            if ($rk) { $rk.SetValue('Enabled', 0, [Microsoft.Win32.RegistryValueKind]::DWord); $rk.Close(); $done = $true }
        } catch { }
    }
    if ($done) { $off++ } else { $failed.Add($name) }
}
L ("event channels switched off: $off, could not switch off: " + $failed.Count)
foreach ($f in $failed) { L ('  stays on: ' + $f) }

# 2. ETW autologgers
$al = 0
foreach ($k in @(Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger' -ErrorAction SilentlyContinue)) {
    $v = $null; try { $v = $k.GetValue('Start') } catch { }
    if ($v -is [int] -and $v -ne 0) {
        try { Set-ItemProperty -LiteralPath $k.PSPath -Name 'Start' -Value 0 -Type DWord -ErrorAction Stop; $al++ } catch { L ('  autologger not changed: ' + $k.PSChildName) }
    }
}
L "autologgers switched off: $al"

# 3. audit policy: no success or failure auditing in any category
$backup = Join-Path $Root 'Backup\Original\auditpol.csv'
if ((Test-Path -LiteralPath $backup) -and (Get-Item -LiteralPath $backup).Length -gt 0) {
    & auditpol.exe /set /category:* /success:disable /failure:disable 2>&1 | Out-Null
L ('audit policy off (exit code ' + $LASTEXITCODE + ')')
} else { L 'No policy backup. Leaving current audit policy unchanged.' }

# 4. clear what is already there (channels that cannot be cleared are skipped)
$cleared = 0
foreach ($log in @(Get-WinEvent -ListLog * -ErrorAction SilentlyContinue | Where-Object { $_.RecordCount -gt 0 })) {
    if ($log.LogName -eq "Microsoft-Windows-Diagnostics-Performance/Operational") { continue }
    & wevtutil.exe cl $log.LogName 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) { $cleared++ }
}
L "logs cleared: $cleared"
L '--- Disable-Logging done (restart to stop the autologgers and the channels set through the registry)'
exit 0
