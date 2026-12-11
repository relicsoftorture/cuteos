<#
    Install-NicDriver.ps1 - PUPPYOS

    Installs YOUR Realtek 2.5GbE driver (rt25cx21x64, version 1125.031.50.0603, dated 06/03/2026)
    for the Realtek Gaming 2.5GbE controller (PCI\VEN_10EC&DEV_8125).

    Why this is needed: CuteOS stops Windows Update from installing drivers
    (ExcludeWUDriversInQualityUpdate=1, SearchOrderConfig=0), so whatever driver Windows Setup put on
    the NIC stays there. This puts your version on it instead.

    Files (Executables\Drivers\Realtek-2.5GbE), checked before anything is installed:
      rt25cx21x64.inf  SHA-256 c87df396f99d04a10c76a7805a89c967ba58e8a18977af9ce968da71216e35f9
      rt25cx21x64.sys  SHA-256 caa1c7e29e2e4fbce533c71e3c674429ae1b38c3537f863ce21d798841fffc41
      rt25cx21x64.cat  SHA-256 98a12778b9a0d5dadb1dd4d8e23e64857b035baf7e2ee265a89368cdcbeb87ca
    The catalog is signed by "Microsoft Windows Hardware Compatibility Publisher" (WHQL) and lists
    the hashes of the .inf and .sys. Windows checks that signature again when it installs.

    Steps: pnputil /add-driver /install. If Windows keeps another driver on the device (for example
    because it ranks a different version higher), the driver is forced onto the device with
    UpdateDriverForPlugAndPlayDevices. The NIC drops its link for a few seconds while this happens.

    Log: C:\ProgramData\PUPPYOS\nic-driver.log
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Continue'
$Root = Join-Path $env:ProgramData 'PUPPYOS'
if (-not (Test-Path $Root)) { New-Item -ItemType Directory -Path $Root -Force | Out-Null }
$LogPath = Join-Path $Root 'nic-driver.log'
function Log([string]$m) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
    Write-Host $line
    try { Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8 } catch { }
}
Log '===== Install-NicDriver ====='

$dir  = Join-Path $PSScriptRoot 'Drivers\Realtek-2.5GbE'
$inf  = Join-Path $dir 'rt25cx21x64.inf'
$want = '1125.31.50.603'   # how Windows reports DriverVer 1125.031.50.0603
$hashes = @{
    'rt25cx21x64.inf' = 'c87df396f99d04a10c76a7805a89c967ba58e8a18977af9ce968da71216e35f9'
    'rt25cx21x64.sys' = 'caa1c7e29e2e4fbce533c71e3c674429ae1b38c3537f863ce21d798841fffc41'
    'rt25cx21x64.cat' = '98a12778b9a0d5dadb1dd4d8e23e64857b035baf7e2ee265a89368cdcbeb87ca'
}
foreach ($k in $hashes.Keys) {
    $f = Join-Path $dir $k
    if (-not (Test-Path $f)) { Log "missing $f - not installing"; exit 0 }
    $h = (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash.ToLower()
    if ($h -ne $hashes[$k]) { Log "SHA-256 MISMATCH for $k ($h) - not installing"; exit 0 }
}
Log 'driver files SHA-256 verified'
try {
    $sig = Get-AuthenticodeSignature -LiteralPath (Join-Path $dir 'rt25cx21x64.cat')
    Log ("catalog signature: {0} | {1}" -f $sig.Status, $sig.SignerCertificate.Subject)
} catch { }

function Get-Nics {
    @(Get-PnpDevice -Class Net -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like 'PCI\VEN_10EC&DEV_8125*' })
}
function Test-Want([string]$v) { try { return ([version]$v) -eq ([version]$want) } catch { return $false } }
function Get-DrvVer($dev) {
    try { (Get-PnpDeviceProperty -InstanceId $dev.InstanceId -KeyName 'DEVPKEY_Device_DriverVersion' -ErrorAction Stop).Data } catch { '' }
}

$nics = Get-Nics
if (-not $nics.Count) { Log 'no Realtek 8125 found - the driver is only added to the driver store' }
foreach ($n in $nics) { Log ("before: {0} | {1} | driver {2}" -f $n.FriendlyName, $n.InstanceId, (Get-DrvVer $n)) }

Log 'pnputil /add-driver /install'
& pnputil.exe /add-driver "$inf" /install 2>&1 | ForEach-Object { if ("$_".Trim()) { Log ('  ' + $_) } }
Log ("pnputil exit code {0}" -f $LASTEXITCODE)
Start-Sleep -Seconds 5

$nics = Get-Nics
$left = @($nics | Where-Object { -not (Test-Want (Get-DrvVer $_)) })
if ($left.Count) {
    Log 'Windows kept another driver on the NIC - forcing this one'
    $src = @'
using System;
using System.Runtime.InteropServices;
public static class PuppyNewDev {
    [DllImport("newdev.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern bool UpdateDriverForPlugAndPlayDevicesW(IntPtr hwnd, string hardwareId, string infPath, uint flags, out bool reboot);
}
'@
    try { Add-Type -TypeDefinition $src -ErrorAction Stop } catch { Log ('Add-Type failed: ' + $_.Exception.Message) }
    foreach ($n in $left) {
        try {
            $hwid = @((Get-PnpDeviceProperty -InstanceId $n.InstanceId -KeyName 'DEVPKEY_Device_HardwareIds' -ErrorAction Stop).Data)[0]
            $reboot = $false
            $ok = [PuppyNewDev]::UpdateDriverForPlugAndPlayDevicesW([IntPtr]::Zero, $hwid, $inf, 1, [ref]$reboot)   # 1 = INSTALLFLAG_FORCE
            $err = [Runtime.InteropServices.Marshal]::GetLastWin32Error()
            Log ("forced on {0}: ok={1} win32error={2} rebootNeeded={3}" -f $hwid, $ok, $err, $reboot)
        } catch { Log ('force failed: ' + $_.Exception.Message) }
    }
    Start-Sleep -Seconds 5
}

foreach ($n in (Get-Nics)) {
    $v = Get-DrvVer $n
    Log ("after:  {0} | driver {1} | {2}" -f $n.FriendlyName, $v, $(if (Test-Want $v) { 'OK - your driver is active' } else { 'NOT your version' }))
}
exit 0
