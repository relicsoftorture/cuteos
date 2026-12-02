<# Restore the saved wired-Ethernet Interrupt Moderation value. #>
[CmdletBinding()]
param([string]$BackupPath)
$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($BackupPath)) { $BackupPath = Join-Path $env:ProgramData 'PUPPYOS\HardwareAudit\LowLatencyEthernet-Backup.json' }
if (-not (Test-Path $BackupPath)) { throw "Backup not found: $BackupPath" }
$backup = Get-Content -Path $BackupPath -Raw | ConvertFrom-Json
if (-not $backup.AdapterName -or -not $backup.RegistryKeyword) { throw 'Backup file is incomplete.' }
if (-not (Get-Command Set-NetAdapterAdvancedProperty -ErrorAction SilentlyContinue)) { throw 'NetAdapter cmdlet is unavailable.' }
if ($null -ne $backup.DisplayValue -and [string]$backup.DisplayValue -ne '') {
    Set-NetAdapterAdvancedProperty -Name $backup.AdapterName -RegistryKeyword $backup.RegistryKeyword -DisplayValue ([string]$backup.DisplayValue) -NoRestart -ErrorAction Stop
} else {
    Set-NetAdapterAdvancedProperty -Name $backup.AdapterName -RegistryKeyword $backup.RegistryKeyword -RegistryValue ([string]$backup.RegistryValue) -NoRestart -ErrorAction Stop
}
Write-Host "Restored $($backup.RegistryKeyword) on $($backup.AdapterName). A network adapter restart may be needed."
