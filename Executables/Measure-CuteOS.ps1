<#
    Measure-CuteOS.ps1 - before/after numbers, read-only (3.44.0).
      .\Measure-CuteOS.ps1 -Label before        saves a snapshot to C:\ProgramData\PUPPYOS\Measure\<label>.json
      .\Measure-CuteOS.ps1 -Label after
      .\Measure-CuteOS.ps1 -Compare before,after    prints the two side by side
    Records: used RAM, process count, running services, startup entries, last boot time (from the event log
    when readable). Measure idle - same apps open each time - or the RAM numbers mean little.
#>
param([string]$Label = '', [string[]]$Compare = @(), [string]$Dir = (Join-Path $env:ProgramData 'PUPPYOS\Measure'), [switch]$OnlyIfMissing)
$ErrorActionPreference = 'Continue'
New-Item -ItemType Directory -Path $Dir -Force | Out-Null

function Take-Snapshot {
    $os = Get-CimInstance Win32_OperatingSystem
    $startup = 0
    foreach ($p in 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run', 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Run',
                   'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Run') {
        $k = Get-Item $p -ErrorAction SilentlyContinue
        if ($k) { $startup += @($k.GetValueNames() | Where-Object { $_ }).Count }
    }
    foreach ($d in [Environment]::GetFolderPath('Startup'), [Environment]::GetFolderPath('CommonStartup')) {
        if (Test-Path $d) { $startup += @(Get-ChildItem $d -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' }).Count }
    }
    $boot = $null
    try {
        $e = Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Diagnostics-Performance/Operational'; Id = 100 } -MaxEvents 1 -ErrorAction Stop
        if (!$os.LastBootUpTime -or $e.TimeCreated -lt $os.LastBootUpTime) { throw 'No reading from this boot.' }
        $xml = [xml]$e.ToXml()
        $boot = [math]::Round((($xml.Event.EventData.Data | Where-Object { $_.Name -eq 'BootTime' }).'#text' -as [double]) / 1000, 1)
        if ($boot -le 0) { $boot = $null }
    } catch { $boot = $null }
    [pscustomobject]@{
        Taken        = (Get-Date).ToString('s')
        UsedRamMB    = [int](($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / 1024)
        Processes    = @(Get-Process).Count
        Services     = @(Get-Service | Where-Object { $_.Status -eq 'Running' }).Count
        StartupItems = $startup
        BootSeconds  = $boot
    }
}

if ($Compare.Count -ge 2) {
    $a = Get-Content (Join-Path $Dir ($Compare[0] + '.json')) -Raw | ConvertFrom-Json
    $b = Get-Content (Join-Path $Dir ($Compare[1] + '.json')) -Raw | ConvertFrom-Json
    $rows = foreach ($n in 'UsedRamMB', 'Processes', 'Services', 'StartupItems', 'BootSeconds') {
        $d = $null
        if ($a.$n -ne $null -and $b.$n -ne $null) { $d = [math]::Round($b.$n - $a.$n, 1) }
        [pscustomobject]@{ Metric = $n; ($Compare[0]) = $a.$n; ($Compare[1]) = $b.$n; Change = $d }
    }
    $rows | Format-Table -AutoSize
    exit 0
}
if (-not $Label) { Write-Host 'Usage: Measure-CuteOS.ps1 -Label before   |   -Compare before,after'; exit 1 }
$file = Join-Path $Dir ($Label + '.json')
if ($OnlyIfMissing -and (Test-Path $file)) { Write-Host ('Snapshot ' + $Label + ' already exists - kept.'); exit 0 }
$snap = Take-Snapshot
$snap | ConvertTo-Json | Set-Content -Path $file -Encoding UTF8
$snap | Format-List
Write-Host ('Saved ' + $file)
