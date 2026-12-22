<#
    Backup-Services.ps1 - runs once, before CuteOS changes anything (3.44.0).
    Saves the ORIGINAL start type of every service and driver to C:\ProgramData\PUPPYOS\Backup\Original\
      services.reg          - for Windows that still starts (double-click, or reg import)
      services-offline.reg  - same values, pointed at an offline SYSTEM hive (for Restore-Offline.cmd)
    and copies Restore-Offline.cmd next to them. Existing backups are never overwritten, so a second
    run of the playbook cannot replace the original state with an already-changed one.
    Read-only on the system: it only writes files under ProgramData.
#>
param([string]$Root = (Join-Path $env:ProgramData 'PUPPYOS\Backup'))
$ErrorActionPreference = 'Continue'
$orig = Join-Path $Root 'Original'
$live = Join-Path $orig 'services.reg'
$off = Join-Path $orig 'services-offline.reg'
New-Item -ItemType Directory -Path $orig -Force | Out-Null
if ((Test-Path $live) -and (Test-Path $off)) { Write-Host 'Service backup already exists - kept.' }
else {

$liveText = New-Object System.Text.StringBuilder
$offText = New-Object System.Text.StringBuilder
[void]$liveText.AppendLine('Windows Registry Editor Version 5.00')
[void]$offText.AppendLine('Windows Registry Editor Version 5.00')
$count = 0
foreach ($k in (Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Services' -ErrorAction SilentlyContinue)) {
    $name = $k.PSChildName
    $start = $null
    try { $start = $k.GetValue('Start') } catch { }
    if ($start -isnot [int]) { continue }
    $hex = ('{0:x8}' -f $start)
    [void]$liveText.AppendLine('')
    [void]$liveText.AppendLine('[HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\' + $name + ']')
    [void]$liveText.AppendLine('"Start"=dword:' + $hex)
    [void]$offText.AppendLine('')
    [void]$offText.AppendLine('[HKEY_LOCAL_MACHINE\CUTEOS_OFFLINE\ControlSet001\Services\' + $name + ']')
    [void]$offText.AppendLine('"Start"=dword:' + $hex)
    $count++
}
# .reg files must be UTF-16 LE with a BOM for reg import
[IO.File]::WriteAllText($live, $liveText.ToString(), [Text.Encoding]::Unicode)
[IO.File]::WriteAllText($off, $offText.ToString(), [Text.Encoding]::Unicode)
Write-Host ('Saved the start type of {0} services and drivers to {1}' -f $count, $orig)
}

# ---- logging state (for Restore-Logging.ps1): ETW autologger start values, enabled event channels, audit policy
$al = Join-Path $orig 'autologgers.reg'
if (-not (Test-Path $al)) {
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('Windows Registry Editor Version 5.00')
    $n = 0
    foreach ($k in (Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger' -ErrorAction SilentlyContinue)) {
        $v = $null; try { $v = $k.GetValue('Start') } catch { }
        if ($v -isnot [int]) { continue }
        [void]$sb.AppendLine(''); [void]$sb.AppendLine('[HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Control\WMI\Autologger\' + $k.PSChildName + ']'); [void]$sb.AppendLine('"Start"=dword:' + ('{0:x8}' -f $v)); $n++
    }
    [IO.File]::WriteAllText($al, $sb.ToString(), [Text.Encoding]::Unicode)
    Write-Host ('Saved {0} ETW autologger start values.' -f $n)
}
$ch = Join-Path $orig 'eventlog-channels-enabled.txt'
if (-not (Test-Path $ch)) {
    $names = @(Get-WinEvent -ListLog * -ErrorAction SilentlyContinue | Where-Object { $_.IsEnabled } | ForEach-Object { $_.LogName })
    Set-Content -Path $ch -Value $names -Encoding UTF8
    Write-Host ('Saved the list of {0} enabled event channels.' -f $names.Count)
}
$au = Join-Path $orig 'auditpol.csv'
if (-not (Test-Path $au)) {
    $stage = Join-Path $orig ("audit-{0}.csv" -f [guid]::NewGuid())
    try {
        & auditpol.exe /backup /file:"$stage" 2>&1 | Out-Null
        if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $stage) -or (Get-Item -LiteralPath $stage).Length -eq 0) {
            throw 'Windows did not export the audit policy.'
        }
        [IO.File]::Move($stage, $au)
        Write-Host 'Saved the audit policy.'
    } catch { Write-Warning $_.Exception.Message }
    finally { if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage } }
}

$readme = @(
    'CuteOS service and logging backup',
    '',
    'Original\services.reg          Windows still starts: double-click it (or: reg import) to put every service back to its original start type. Restart afterwards.',
    'Original\services-offline.reg  Used by Restore-Offline.cmd.',
    '',
    'Windows does not start any more:',
    '  1. Boot into the recovery environment (interrupt boot 3 times, or boot install media > Repair your computer).',
    '  2. Troubleshoot > Advanced options > Command Prompt.',
    '  3. Find the Windows drive (usually C: or D: in recovery):  dir D:\ProgramData\PUPPYOS\Backup',
    '  4. Run:  D:\ProgramData\PUPPYOS\Backup\Restore-Offline.cmd',
    '  5. Close the window and choose Continue.',
    '',
    'Only start types are restored. Registry tweaks are undone from CuteTool > Windows tweaks.',
    '',
    'Logging was turned off by Disable-Logging.ps1 (last step of the playbook). To turn it back on:',
    '  Run as administrator:  powershell -ExecutionPolicy Bypass -File "C:\ProgramData\PUPPYOS\Backup\Restore-Logging.ps1"',
    '  It re-enables the event channels, ETW autologgers and audit policy saved in Original\ (state at the first 3.44.0 run). Restart afterwards.'
)
Set-Content -Path (Join-Path $Root 'README.txt') -Value $readme -Encoding ASCII

foreach ($f in 'Restore-Offline.cmd', 'Restore-Logging.ps1') { $src = Join-Path $PSScriptRoot $f; if (Test-Path $src) { Copy-Item $src (Join-Path $Root $f) -Force } }
exit 0
