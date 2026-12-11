# Apply-Disk-Extras.ps1 - disk write-cache values from the extra config (equivalent of its "nvme" for-loop).
# Sets UserWriteCacheSetting=1 and CacheIsPowerProtected=1 under every DiskDrive device's "Device Parameters\Disk".
# WARNING: CacheIsPowerProtected=1 tells Windows the drive's write cache survives power loss, so Windows stops
# sending cache-flush commands. Drives without power-loss protection can lose data or corrupt NTFS on a power cut.
# To undo: delete both values (or set CacheIsPowerProtected to 0) under each Enum\...\Device Parameters\Disk key.
$ErrorActionPreference = 'SilentlyContinue'
$diskClass = '{4d36e967-e325-11ce-bfc1-08002be10318}'
Get-ChildItem 'HKLM:\SYSTEM\CurrentControlSet\Enum' -Recurse | Where-Object { $_.GetValue('ClassGUID') -eq $diskClass } | ForEach-Object {
    $key = Join-Path $_.PSPath 'Device Parameters\Disk'
    if (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
    New-ItemProperty -Path $key -Name 'UserWriteCacheSetting' -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path $key -Name 'CacheIsPowerProtected' -Value 1 -PropertyType DWord -Force | Out-Null
}
exit 0
