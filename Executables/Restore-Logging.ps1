<#
    Restore-Logging.ps1 - puts logging back the way it was at the first CuteOS 3.44.0 run.
    Run as administrator. Reads C:\ProgramData\PUPPYOS\Backup\Original\ (written by Backup-Services.ps1):
      eventlog-channels-enabled.txt  event channels that were on   -> turned on again
      autologgers.reg                ETW autologger start values   -> imported
      auditpol.csv                   audit policy                  -> restored
    Restart afterwards. Log: C:\ProgramData\PUPPYOS\disable-logging.log
#>
param([string]$Root = (Join-Path $env:ProgramData 'PUPPYOS'))
$ErrorActionPreference = 'Continue'
$orig = Join-Path $Root 'Backup\Original'
$logFile = Join-Path $Root 'disable-logging.log'
function L([string]$m) { Add-Content -Path $logFile -Value ((Get-Date).ToString('s') + '  ' + $m) -Encoding UTF8; Write-Host $m }
L '--- Restore-Logging start'
if (-not (Test-Path $orig)) { L "No backup folder at $orig - nothing to restore."; exit 1 }

$chanBase = 'SOFTWARE\Microsoft\Windows\CurrentVersion\WINEVT\Channels\'
$f = Join-Path $orig 'eventlog-channels-enabled.txt'
if (Test-Path $f) {
    $on = 0
    foreach ($name in @(Get-Content $f -Encoding UTF8 | Where-Object { $_ })) {
        $done = $false
        try { $cfg = New-Object System.Diagnostics.Eventing.Reader.EventLogConfiguration $name; $cfg.IsEnabled = $true; $cfg.SaveChanges(); $done = $true } catch { }
        try {
            $rk = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($chanBase + $name, $true)
            if ($rk) { $rk.SetValue('Enabled', 1, [Microsoft.Win32.RegistryValueKind]::DWord); $rk.Close(); $done = $true }
        } catch { }
        if ($done) { $on++ }
    }
    L "event channels turned on again: $on"
} else { L 'eventlog-channels-enabled.txt not found - channels not restored' }

$reg = Join-Path $orig 'autologgers.reg'
if (Test-Path $reg) { & reg.exe import "$reg" 2>&1 | Out-Null; L ('autologger start values imported (exit code ' + $LASTEXITCODE + ')') } else { L 'autologgers.reg not found' }

$au = Join-Path $orig 'auditpol.csv'
if (Test-Path $au) { & auditpol.exe /restore /file:"$au" 2>&1 | Out-Null; L ('audit policy restored (exit code ' + $LASTEXITCODE + ')') } else { L 'auditpol.csv not found' }
L '--- Restore-Logging done - restart Windows'
exit 0
