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
if ((Test-Path $live) -and (Test-Path $off)) { Write-Host 'Service backup already exists - kept.'; exit 0 }
New-Item -ItemType Directory -Path $orig -Force | Out-Null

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

$cmd = Join-Path $PSScriptRoot 'Restore-Offline.cmd'
if (Test-Path $cmd) { Copy-Item $cmd (Join-Path $Root 'Restore-Offline.cmd') -Force }
$readme = @(
    'CuteOS service backup',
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
    'Only start types are restored. Registry tweaks are undone from CuteTool > Windows tweaks.'
)
Set-Content -Path (Join-Path $Root 'README.txt') -Value $readme -Encoding ASCII
Write-Host ('Saved the start type of {0} services and drivers to {1}' -f $count, $orig)
exit 0
