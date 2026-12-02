<#
    Collect-TuningInfo.ps1 - PUPPYOS Manual\Tuning
    Read-only. Collects what's needed for the BIOS / undervolt / RAM tuning and saves it to
    "PUPPYOS-tuning-info.txt" on your desktop. Send that file back. Changes nothing.
#>
$ErrorActionPreference = 'SilentlyContinue'
$o = New-Object System.Collections.Generic.List[string]
function H($t) { $o.Add(''); $o.Add("==== $t ====") }
function A($t) { $o.Add("$t") }

A ("PUPPYOS tuning info - {0}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm'))

H 'System'
$os = Get-CimInstance Win32_OperatingSystem
A ("Windows: {0} build {1}.{2}" -f $os.Caption, $os.BuildNumber, (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').UBR)
$bb = Get-CimInstance Win32_BaseBoard; $bi = Get-CimInstance Win32_BIOS
A ("Board: {0} {1} (rev {2})" -f $bb.Manufacturer, $bb.Product, $bb.Version)
A ("BIOS: {0} | {1} | date {2}" -f $bi.Manufacturer, $bi.SMBIOSBIOSVersion, $(if ($bi.ReleaseDate) { $bi.ReleaseDate.ToString('yyyy-MM-dd') } else { '?' }))

H 'CPU'
$c = Get-CimInstance Win32_Processor | Select-Object -First 1
A ("{0}" -f $c.Name.Trim())
A ("Cores {0} | logical {1} | base {2} MHz | current {3} MHz" -f $c.NumberOfCores, $c.NumberOfLogicalProcessors, $c.MaxClockSpeed, $c.CurrentClockSpeed)
$k = Get-ItemProperty 'HKLM:\HARDWARE\DESCRIPTION\System\CentralProcessor\0'
foreach ($n in 'Update Revision', 'Previous Update Revision') {
    $b = $k.$n
    if ($b -and $b.Length -ge 8) { A ("{0}: 0x{1:X}" -f $n, [BitConverter]::ToUInt32($b, 4)) }
}
A '(microcode 0x12B or newer = Intel Vmin-shift fix present)'

H 'RAM modules'
$total = 0
foreach ($m in Get-CimInstance Win32_PhysicalMemory) {
    $total += $m.Capacity
    A ("{0} | {1} | {2} | part {3} | {4} GB | rated {5} MT/s | running {6} MT/s | {7} mV" -f `
        $m.DeviceLocator, $m.BankLabel, $m.Manufacturer, ("$($m.PartNumber)".Trim()), [math]::Round($m.Capacity / 1GB),
        $m.Speed, $m.ConfiguredClockSpeed, $m.ConfiguredVoltage)
}
A ("Total: {0} GB" -f [math]::Round($total / 1GB))
A ("Slots on board: {0}" -f ((Get-CimInstance Win32_PhysicalMemoryArray | Measure-Object MemoryDevices -Sum).Sum))

H 'Errors in the last 30 days'
$since = (Get-Date).AddDays(-30)
$whea = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-WHEA-Logger'; StartTime = $since })
A ("WHEA hardware errors: {0}" -f $whea.Count)
$whea | Select-Object -First 5 | ForEach-Object { A ("  {0}  id {1}  {2}" -f $_.TimeCreated.ToString('MM-dd HH:mm'), $_.Id, (($_.Message -split "`n")[0]).Trim()) }
$kp = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-Kernel-Power'; Id = 41; StartTime = $since })
A ("Unexpected shutdowns/reboots (Kernel-Power 41): {0}" -f $kp.Count)
$bc = @(Get-WinEvent -FilterHashtable @{ LogName = 'System'; ProviderName = 'Microsoft-Windows-WER-SystemErrorReporting'; StartTime = $since })
A ("Bluescreens (BugCheck): {0}" -f $bc.Count)
$bc | Select-Object -First 3 | ForEach-Object { A ("  {0}  {1}" -f $_.TimeCreated.ToString('MM-dd HH:mm'), (($_.Message -split "`n")[0]).Trim()) }
$ae = @(Get-WinEvent -FilterHashtable @{ LogName = 'Application'; Id = 1000; StartTime = $since } | Where-Object { $_.Message -match 'javaw|java\.exe|FortniteClient|VALORANT' })
A ("Game/Java crashes (App error 1000): {0}" -f $ae.Count)

H 'Power / security'
A ("Active power plan: {0}" -f ((powercfg /getactivescheme) -join ' '))
$dg = Get-CimInstance -Namespace root\Microsoft\Windows\DeviceGuard -ClassName Win32_DeviceGuard
A ("VBS status (0 off, 2 running): {0}" -f $dg.VirtualizationBasedSecurityStatus)
A ("Win32PrioritySeparation: 0x{0:X}" -f (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\PriorityControl').Win32PrioritySeparation)

H 'GPU'
Get-CimInstance Win32_VideoController | ForEach-Object { A ("{0} | driver {1}" -f $_.Name, $_.DriverVersion) }

$file = Join-Path ([Environment]::GetFolderPath('Desktop')) 'PUPPYOS-tuning-info.txt'
$o -join "`r`n" | Set-Content -LiteralPath $file -Encoding UTF8
Write-Host ($o -join "`r`n")
Start-Process notepad.exe "`"$file`""
