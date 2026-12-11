<#
PUPPYOS Hardware-Aware Compatibility Check
Target: Windows 11 22H2 (build 22621)
Default: inventory/audit only. No hardware settings are changed.
Optional: -ApplyLowLatencyEthernet applies Interrupt Moderation = Disabled only
when exactly one active physical wired NIC exposes that exact supported value.
#>
[CmdletBinding()]
param(
    [switch]$AuditOnly,
    [switch]$ApplyLowLatencyEthernet
)

$ErrorActionPreference = 'SilentlyContinue'
$reportRoot = Join-Path $env:ProgramData 'PUPPYOS\HardwareAudit'
New-Item -Path $reportRoot -ItemType Directory -Force | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$rows = New-Object System.Collections.Generic.List[object]
$inventory = [ordered]@{}

function Add-CheckRow {
    param([string]$Area,[string]$Detected,[string]$ExtraTweak,[string]$Gate,[string]$ExpectedBenefit,[string]$TradeOff,[string]$Decision)
    $rows.Add([pscustomobject]@{
        Area=$Area; Detected=$Detected; ExtraTweak=$ExtraTweak; HardwareOrDriverCheck=$Gate
        ExpectedBenefit=$ExpectedBenefit; TradeOff=$TradeOff; Decision=$Decision
    }) | Out-Null
}

$os = Get-CimInstance Win32_OperatingSystem
$cs = Get-CimInstance Win32_ComputerSystem
$enclosure = Get-CimInstance Win32_SystemEnclosure
$cpu = @(Get-CimInstance Win32_Processor)
$gpus = @(Get-CimInstance Win32_VideoController | Where-Object { $_.Name -notmatch 'Microsoft Basic|Remote Display' })
$batteries = @(Get-CimInstance Win32_Battery)
$chassisTypes = @()
if ($enclosure -and $enclosure.ChassisTypes) { $chassisTypes = @($enclosure.ChassisTypes | ForEach-Object { [int]$_ }) }
$build = 0
if ($os -and $os.BuildNumber) { [void][int]::TryParse([string]$os.BuildNumber,[ref]$build) }
$isTargetBuild = ($build -eq 22621)

$inventory.OS = [pscustomobject]@{ Caption=$os.Caption; Version=$os.Version; Build=$build; TargetBuild='22621'; IsTargetBuild=$isTargetBuild }
$inventory.System = [pscustomobject]@{ Manufacturer=$cs.Manufacturer; Model=$cs.Model; SystemType=$cs.SystemType; ChassisTypes=$chassisTypes; BatteryPresent=($batteries.Count -gt 0) }
$inventory.CPU = @($cpu | ForEach-Object { [pscustomobject]@{ Name=$_.Name; Manufacturer=$_.Manufacturer; Cores=$_.NumberOfCores; LogicalProcessors=$_.NumberOfLogicalProcessors; MaxClockMHz=$_.MaxClockSpeed; VirtualizationFirmwareEnabled=$_.VirtualizationFirmwareEnabled; VMMonitorModeExtensions=$_.VMMonitorModeExtensions; SecondLevelAddressTranslationExtensions=$_.SecondLevelAddressTranslationExtensions; DEPAvailable=$_.DataExecutionPrevention_Available } })
$inventory.GPU = @($gpus | ForEach-Object { [pscustomobject]@{ Name=$_.Name; DriverVersion=$_.DriverVersion; DriverDate=$_.DriverDate; PNPDeviceID=$_.PNPDeviceID } })

if (-not $isTargetBuild) {
    Add-CheckRow 'OS compatibility' "Build $build" 'All CuteOS hardware-sensitive actions' 'This port is intended for build 22621 only.' 'None; this is a safety gate.' 'Applying 22H2-targeted settings on another build is unsupported.' 'AUDIT ONLY: hardware changes blocked because build is not 22621.'
} else {
    Add-CheckRow 'OS compatibility' "Build $build" 'All CuteOS hardware-sensitive actions' 'Build 22621 confirmed.' 'Allows checks to continue.' 'Does not prove each driver/setting is compatible.' 'Target build confirmed.'
}

# Chassis and battery classification: never infer desktop from an unknown chassis code.
$desktopCodes = @(3,4,5,6,7,15,16,17,23)
$laptopCodes = @(8,9,10,11,12,14,30,31,32)
$formFactor = 'Unknown'
if ($chassisTypes | Where-Object { $desktopCodes -contains $_ }) { $formFactor='Desktop/server-style chassis' }
elseif (($chassisTypes | Where-Object { $laptopCodes -contains $_ }) -or $batteries.Count -gt 0) { $formFactor='Portable/tablet or battery-equipped system' }
$inventory.System | Add-Member -NotePropertyName FormFactor -NotePropertyValue $formFactor -Force
Add-CheckRow 'Chassis / ACPI' "$formFactor; ChassisTypes=$($chassisTypes -join ','); Battery=$($batteries.Count -gt 0)" 'CuteOS disables PCI standard ISA bridge and Microsoft ACPI WMI on ChassisTypes[0] <= 7.' 'CuteOS checks a chassis number but treats unknown values <=7 as desktop; this script requires a known desktop code.' 'No validated gaming/FPS gain from disabling these ACPI/platform interfaces.' 'May break sensor reporting, thermal/power management, WMI ACPI functions or platform services.' 'Detection only: ACPI/ISA devices and services are kept enabled.'

# Query CuteOS's specifically named ACPI/platform devices, but never disable them.
$targetNames = @('ACPI Processor Aggregator','ACPI Thermal Zone','ACPI Wake Alarm','Intel(R) Platform Monitoring Technology Device','PCI standard ISA bridge','Microsoft Windows Management Interface for ACPI')
$pnpAll = @()
try { $pnpAll = @(Get-PnpDevice -PresentOnly -ErrorAction Stop) } catch { }
$inventory.TargetPnpDevices = @()
$platformServices = @(Get-CimInstance Win32_Service -Filter "Name='WmiAcpi' OR Name='msisadrv'" | ForEach-Object { [pscustomobject]@{Name=$_.Name;State=$_.State;StartMode=$_.StartMode} })
$inventory.PlatformServices = $platformServices
foreach ($name in $targetNames) {
    $found = @($pnpAll | Where-Object { $_.FriendlyName -eq $name })
    $state = if ($found.Count -gt 0) { ($found | ForEach-Object { "$($_.FriendlyName):$($_.Status)" }) -join '; ' } else { 'Not present or not enumerated' }
    $inventory.TargetPnpDevices += [pscustomobject]@{ Name=$name; Devices=$state }
    Add-CheckRow 'ACPI / platform PnP' $state "Disable-PnpDevice for '$name'" 'Exact friendly-name match only; no check for OEM dependency, firmware role or platform-driver relationship.' 'No reliable performance gain established by the supplied playbook.' 'Could disable thermal zones, CPU power aggregation, wake alarms, management telemetry or ACPI interfaces.' 'Detection only: device left unchanged.'
}

# Detect whether the legacy WMI device-power interface is present and what it currently reports.
$devicePowerRows = @()
try { $devicePowerRows = @(Get-CimInstance -Namespace root/wmi -ClassName MSPower_DeviceEnable -ErrorAction Stop | Select-Object -First 100 | ForEach-Object { [pscustomobject]@{InstanceName=$_.InstanceName;Enabled=$_.Enable} }) } catch { }
$inventory.DevicePowerManagement = [pscustomobject]@{ InterfaceAvailable=($devicePowerRows.Count -gt 0); Sample=$devicePowerRows }
Add-CheckRow 'Per-device power management' "MSPower_DeviceEnable entries sampled=$($devicePowerRows.Count); interface present=$($devicePowerRows.Count -gt 0)" 'CuteOS sets Enable=$false for every MSPower_DeviceEnable instance and recursively changes many device power registry values.' 'Checks whether the WMI interface exists and records a sample; does not assume all devices should have power management disabled.' 'May reduce wake latency for a specific peripheral with a diagnosed issue; no general FPS/latency gain proven.' 'Can raise power use and interfere with sleep, battery life and device runtime power states.' 'Detection only: per-device power management remains unchanged.'

# USB host controllers and connected USB devices.
$usbDevices = @($pnpAll | Where-Object { $_.Class -eq 'USB' -or $_.InstanceId -like 'USB\*' -or $_.InstanceId -like 'USB4\*' })
$usbHosts = @($usbDevices | Where-Object { $_.FriendlyName -match 'Host Controller|eXtensible Host Controller|USB4 Host Router' })
$inventory.USB = [pscustomobject]@{ PresentUsbPnpDevices=$usbDevices.Count; HostControllers=@($usbHosts | ForEach-Object { $_.FriendlyName }); Devices=@($usbDevices | Select-Object -First 80 | ForEach-Object { [pscustomobject]@{Name=$_.FriendlyName;Status=$_.Status;InstanceId=$_.InstanceId} }) }
Add-CheckRow 'USB' "$($usbHosts.Count) host controller(s), $($usbDevices.Count) present USB PnP device(s)" 'CuteOS disables USB LPM / HCS0 idle and performs a broad per-device power-management registry sweep.' 'Detects actual enumerated USB devices/host controllers; CuteOS source applies global and per-instance writes without a per-controller validation.' 'Could reduce wake/resume delay for a specific problematic device; no reliable FPS or polling-rate gain.' 'Higher idle power, reduced battery life, possible sleep/resume or peripheral compatibility issues.' 'Detection only: USB power-management defaults retained.'

# Storage / NVMe / StorPort detection.
$physicalDisks = @()
try { $physicalDisks = @(Get-PhysicalDisk -ErrorAction Stop) } catch { }
$winDisks = @(Get-CimInstance Win32_DiskDrive)
$storageControllers = @($pnpAll | Where-Object { $_.Class -eq 'SCSIAdapter' -or $_.FriendlyName -match 'NVMe|SATA AHCI|RAID Controller|Storage Controller' })
$diskSummary = @($physicalDisks | ForEach-Object { [pscustomobject]@{ FriendlyName=$_.FriendlyName; BusType=[string]$_.BusType; MediaType=[string]$_.MediaType; HealthStatus=[string]$_.HealthStatus; OperationalStatus=($_.OperationalStatus -join ',') } })
if ($diskSummary.Count -eq 0) { $diskSummary = @($winDisks | ForEach-Object { [pscustomobject]@{ FriendlyName=$_.Model; BusType='Unresolved by Get-PhysicalDisk'; MediaType=$_.MediaType; HealthStatus='Unknown'; OperationalStatus='Unknown' } }) }
$nvmeDisks = @($diskSummary | Where-Object { $_.BusType -match 'NVMe' -or $_.FriendlyName -match 'NVMe' })
$inventory.Storage = [pscustomobject]@{ Disks=$diskSummary; Controllers=@($storageControllers | ForEach-Object { [pscustomobject]@{Name=$_.FriendlyName;Status=$_.Status;InstanceId=$_.InstanceId} }); NvmeDetected=($nvmeDisks.Count -gt 0) }
Add-CheckRow 'Storage / NVMe' "$($diskSummary.Count) disk(s); NVMe detected=$($nvmeDisks.Count -gt 0); $($storageControllers.Count) storage controller(s)" 'CuteOS sets stornvme IdlePowerMode / DisableDSTThrottle and writes DisableD3Cold / EnableIdlePowerManagement to all registry entries named StorPort.' 'This script checks actual disk bus/media and present storage controllers; CuteOS does not map each StorPort registry key to a specific safe device before changing it.' 'Possible lower storage idle-to-active latency in some drive/firmware cases; no reproducible general performance gain specified.' 'More power/heat, altered low-power states, possible sleep/resume or controller-specific issues.' 'Detection only: NVMe/StorPort power defaults retained.'

# Network adapters and driver-supported features.
$netAdapters = @()
try { $netAdapters = @(Get-NetAdapter -Physical -ErrorAction Stop) } catch { }
$netRecords = @()
foreach ($nic in $netAdapters) {
    $props = @()
    try { $props = @(Get-NetAdapterAdvancedProperty -Name $nic.Name -AllProperties -ErrorAction Stop) } catch { }
    $im = $props | Where-Object { $_.RegistryKeyword -eq '*InterruptModeration' -or $_.DisplayName -match 'Interrupt Moderation' } | Select-Object -First 1
    $rss = 'Unavailable'
    try { $r = Get-NetAdapterRss -Name $nic.Name -ErrorAction Stop; $rss = [string]$r.Enabled } catch { }
    $lso = 'Unavailable'
    try { $l = Get-NetAdapterLso -Name $nic.Name -ErrorAction Stop; $lso = [string]$l.IPv4Enabled + '/' + [string]$l.IPv6Enabled } catch { }
    $rsc = 'Unavailable'
    try { $rscObj = Get-NetAdapterRsc -Name $nic.Name -ErrorAction Stop; $rsc = [string]$rscObj.IPv4Enabled + '/' + [string]$rscObj.IPv6Enabled } catch { }
    $wireless = ($nic.InterfaceDescription -match '(?i)wi-?fi|wireless|802\.11|wlan')
    $netRecords += [pscustomobject]@{
        Name=$nic.Name; InterfaceDescription=$nic.InterfaceDescription; PhysicalMediaType=[string]$nic.PhysicalMediaType; MediaType=[string]$nic.MediaType; Status=[string]$nic.Status
        LinkSpeed=[string]$nic.LinkSpeed; MacAddress=$nic.MacAddress; InterfaceGuid=[string]$nic.InterfaceGuid
        Wireless=$wireless; InterruptModerationAvailable=($null -ne $im)
        InterruptModerationCurrent=if ($im) { [string]$im.DisplayValue } else { 'Not exposed by driver' }
        InterruptModerationValues=if ($im) { (@($im.ValidDisplayValues) -join '; ') } else { '' }
        RSS=$rss; LSO=$lso; RSC=$rsc
    }
    $desc = "$($nic.Name) / $($nic.InterfaceDescription) / physical media $($nic.PhysicalMediaType) / $($nic.Status) / $($nic.LinkSpeed)"
    $driverGate = if ($im) { "Driver exposes '$($im.DisplayName)' with supported values: $(@($im.ValidDisplayValues) -join '; ')" } else { 'Driver does not expose an Interrupt Moderation advanced property; do not write unknown registry keywords.' }
    Add-CheckRow 'Network adapter' $desc 'CuteOS modifies many class-wide NIC properties (RSS/LSO/RSC/offloads/interrupt moderation/EEE/power) and TCP globals.' $driverGate 'Disabling interrupt moderation may reduce packet batching delay in some wired gaming workloads; no guaranteed ping or FPS improvement.' 'Higher CPU/interrupt load; throughput can fall; settings differ by NIC vendor/driver. RSS/LSO/RSC are left at driver defaults.' 'Detection only unless the optional low-latency Ethernet checkbox is selected.'
}
$inventory.NetworkAdapters = $netRecords
if ($netAdapters.Count -eq 0) {
    Add-CheckRow 'Network adapter' 'No physical network adapters returned by Get-NetAdapter.' 'CuteOS class-wide NIC tweaks' 'No physical NIC inventory is available.' 'No performance gain can be estimated.' 'Forcing class-level settings could alter VPN/virtual/Wi-Fi adapters.' 'No network tweaks applied.'
}

# GPU detection / original PuppyOS NVIDIA profile helper.
$nvidia = @($gpus | Where-Object { $_.Name -match '(?i)nvidia' })
$inventory.NvidiaProfileToolPresent = (Test-Path (Join-Path $PSScriptRoot 'nvidiaProfileInspector.exe'))
$inventory.NvidiaProfileFilePresent = (Test-Path (Join-Path $PSScriptRoot 'v2.nip'))
$gpuDetected = if ($gpus.Count -gt 0) { ($gpus | ForEach-Object { "$($_.Name) [driver $($_.DriverVersion)]" }) -join '; ' } else { 'No discrete/standard GPU identified' }
$gpuDecision = if ($nvidia.Count -gt 0 -and $inventory.NvidiaProfileToolPresent -and $inventory.NvidiaProfileFilePresent) { 'NVIDIA detected and NPI files present; profile is not auto-applied because the supplied profile/driver settings are not verified for this exact GPU/driver.' } elseif ($nvidia.Count -eq 0) { 'No NVIDIA GPU detected; NVIDIA profile not applicable.' } else { 'NVIDIA detected, but NPI executable/profile file is missing.' }
Add-CheckRow 'GPU / NVIDIA' $gpuDetected 'PuppyOS includes NVIDIA Profile Inspector and v2.nip; legacy optimizer contained vendor-specific registry writes.' 'Requires NVIDIA GPU detection plus driver/version and profile review; presence alone is not sufficient to apply opaque profile settings.' 'An appropriate per-game profile can affect frame pacing or image quality, but gains depend on game, GPU and driver.' 'Wrong profile values can reduce performance, alter visuals or stability; global driver registry values are not applied.' $gpuDecision

# Hypervisor / virtualization inventory; no Hyper-V, VBS or DMA settings changed.
$hv = 'Unknown'
try { $hv = [string](Get-CimInstance Win32_ComputerSystem).HypervisorPresent } catch { }
$inventory.Virtualization = [pscustomobject]@{ HypervisorPresent=$hv }
Add-CheckRow 'Virtualization / system role' "HypervisorPresent=$hv" 'CuteOS disables Hyper-V-related devices/services, VBS/HVCI, Credential Guard and DMA remapping.' 'Must inspect actual hypervisor, Windows features, security policy and user workload; hardware presence alone does not prove the feature is unused.' 'No universal gaming gain established from disabling virtualization/security features.' 'Can break WSL2, Hyper-V, Docker, VBS, Credential Guard, anti-cheat or DMA protections.' 'Detection only: virtualization and security features left unchanged.'

# Report all findings. No hardware changes are made in the default/audit path.
$csv = Join-Path $reportRoot "Hardware-Tweak-Check-$stamp.csv"
$json = Join-Path $reportRoot "Hardware-Inventory-$stamp.json"
$txt = Join-Path $reportRoot "Hardware-Tweak-Summary-$stamp.txt"
$rows | Export-Csv -Path $csv -NoTypeInformation -Encoding UTF8
$inventory | ConvertTo-Json -Depth 7 | Set-Content -Path $json -Encoding UTF8
@(
    'PUPPYOS hardware-aware check',
    "Date: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')",
    "Windows build: $build (target: 22621)",
    "System: $($cs.Manufacturer) $($cs.Model) ($formFactor)",
    "CPU: $(($cpu | ForEach-Object { $_.Name }) -join '; ')",
    "GPU: $gpuDetected",
    "Physical network adapters: $($netAdapters.Count)",
    "USB devices/controllers: $($usbDevices.Count)/$($usbHosts.Count)",
    "Storage disks: $($diskSummary.Count); NVMe: $($nvmeDisks.Count -gt 0)",
    '',
    'Default mode changes no hardware settings.',
    'Open the CSV for each detection gate, expected benefit, trade-off and decision.',
    "CSV: $csv",
    "Inventory JSON: $json"
) | Set-Content -Path $txt -Encoding UTF8

if ($ApplyLowLatencyEthernet) {
    if (-not $isTargetBuild) {
        Write-Warning "Ethernet tweak skipped: this playbook only permits hardware changes on build 22621 (detected $build)."
    } else {
        $active = @($netAdapters | Where-Object { $_.Status -eq 'Up' })
        $wired = @($active | Where-Object { ([string]$_.PhysicalMediaType -match '(?i)^802\.3$|ethernet') -and ($_.InterfaceDescription -notmatch '(?i)wi-?fi|wireless|802\.11|wlan|bluetooth|virtual|hyper-v|vmware|vpn|tunnel') })
        if ($wired.Count -ne 1) {
            Write-Warning "Ethernet tweak skipped: requires exactly one active physical wired adapter; detected $($wired.Count). No adapter changed."
        } else {
            $nic = $wired[0]
            $im = @(Get-NetAdapterAdvancedProperty -Name $nic.Name -AllProperties -ErrorAction SilentlyContinue | Where-Object { $_.RegistryKeyword -eq '*InterruptModeration' -or $_.DisplayName -match 'Interrupt Moderation' }) | Select-Object -First 1
            $validDisplay = @()
            if ($im -and $im.ValidDisplayValues) { foreach ($v in @($im.ValidDisplayValues)) { $validDisplay += @(([string]$v -split ';') | ForEach-Object { $_.Trim() }) } }
            $disabledValue = $validDisplay | Where-Object { $_ -ieq 'Disabled' } | Select-Object -First 1
            if ($im -and ([string]$im.DisplayValue -ieq 'Disabled')) {
                Add-CheckRow 'Optional wired Ethernet change' $nic.Name 'Interrupt Moderation = Disabled' 'Driver already reports Disabled.' 'No further change required.' 'No change made.' 'Already disabled; preserved.'
            } elseif (-not $im -or -not $disabledValue) {
                Write-Warning "Ethernet tweak skipped: $($nic.Name) driver does not explicitly advertise Interrupt Moderation = Disabled. No adapter changed."
            } else {
                $backupPath = Join-Path $reportRoot 'LowLatencyEthernet-Backup.json'
                $backup = [pscustomobject]@{ AdapterName=$nic.Name; InterfaceDescription=$nic.InterfaceDescription; RegistryKeyword=$im.RegistryKeyword; DisplayValue=[string]$im.DisplayValue; RegistryValue=[string]$im.RegistryValue; ChangedAt=(Get-Date).ToString('o') }
                $backup | ConvertTo-Json -Depth 4 | Set-Content -Path $backupPath -Encoding UTF8
                try {
                    Set-NetAdapterAdvancedProperty -Name $nic.Name -RegistryKeyword $im.RegistryKeyword -DisplayValue $disabledValue -NoRestart -ErrorAction Stop
                    Add-CheckRow 'Optional wired Ethernet change' "$($nic.Name) / $($nic.InterfaceDescription)" 'Interrupt Moderation = Disabled' "Build 22621; one active physical wired adapter; driver explicitly supports Disabled. Original value saved to $backupPath." 'May reduce packet batching delay on some wired adapters under latency-sensitive traffic; no guaranteed internet ping/FPS gain.' 'Increases CPU usage/interrupt rate; may lower throughput or increase power; effect is NIC/driver/workload-specific. Adapter restart may be needed.' 'Applied without forcing an adapter restart. Restore with Restore-Hardware-Profile.ps1 if results are worse.'
                    $rows | Export-Csv -Path $csv -NoTypeInformation -Encoding UTF8
                    Write-Host "Low-latency Interrupt Moderation setting queued for $($nic.Name). Original value backed up to $backupPath."
                } catch {
                    Write-Warning "Setting failed for $($nic.Name): $($_.Exception.Message)"
                }
            }
        }
    }
}

Write-Host "PUPPYOS hardware check complete. Report folder: $reportRoot"
Write-Host "CSV report: $csv"
Write-Host "Default behavior is audit-only; unsupported hardware is skipped."
