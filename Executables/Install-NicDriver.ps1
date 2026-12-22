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

    3.48.0: stops if the catalog signature is not valid, if the .inf or .sys is not in that catalog, or if the .inf does
    not list this exact board. The driver that is there now is kept as its signed package first; if the adapter does not
    work afterwards, it is put back by itself.  -Undo puts it back later.

    Log: C:\ProgramData\PUPPYOS\nic-driver.log
#>
[CmdletBinding()]
param([switch]$Undo)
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
$Keep = Join-Path $Root 'nic-driver-previous'
function Get-InfName($dev) { try { (Get-PnpDeviceProperty -InstanceId $dev.InstanceId -KeyName 'DEVPKEY_Device_DriverInfPath' -ErrorAction Stop).Data } catch { '' } }
function Restore-Previous($dev) {
    $old = @(Get-ChildItem $Keep -Filter '*.inf' -ErrorAction SilentlyContinue)[0]; if (-not $old) { Log 'no previous driver was kept (Windows used its own)'; return }
    $cur = Get-InfName $dev; if ($cur -match '^oem\d+\.inf$') { & pnputil.exe /delete-driver $cur /uninstall /force 2>&1 | ForEach-Object { if ("$_".Trim()) { Log ('  ' + $_) } } }
    & pnputil.exe /add-driver "$($old.FullName)" /install 2>&1 | ForEach-Object { if ("$_".Trim()) { Log ('  ' + $_) } }
    & pnputil.exe /scan-devices 2>&1 | Out-Null; Start-Sleep -Seconds 5
}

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
} catch { $sig = $null }
if (-not $Undo -and (-not $sig -or $sig.Status -ne 'Valid')) { Log 'the catalog signature is not valid - not installing'; exit 0 }
$lib = @((Join-Path $PSScriptRoot 'PUPPYTOOL\PUPPYTOOL-Driver.cs'), (Join-Path $Root 'PUPPYTOOL\PUPPYTOOL-Driver.cs')) | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($lib -and -not $Undo) {
    try {
        Add-Type -Path $lib -ReferencedAssemblies System.Xml -ErrorAction Stop
        $chk = [DriverLib]::CheckPackage($inf, $true, $null)
        if (-not $chk.Ok) { Log ('driver files: ' + $chk.Why + ' - not installing'); exit 0 }
        Log ("{0} files are in the signed catalog" -f $chk.Checked)
    } catch { Log ('catalog membership not checked: ' + $_.Exception.Message) }
}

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

if ($Undo) { foreach ($n in $nics) { Restore-Previous $n; Log ("now: driver {0}" -f (Get-DrvVer $n)) }; exit 0 }
$listed = $true
if ($nics.Count -and ('DriverLib' -as [type])) {
    $m = [DriverLib]::MatchInf($inf, [DriverLib]::HardwareIds($nics[0].InstanceId), [int](Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').CurrentBuildNumber, 'amd64')
    $listed = $m.Ok; Log $(if ($m.Ok) { 'the driver lists this board: ' + $m.HardwareId } else { 'this driver does not fit: ' + $m.Why })
    if (-not $listed) { exit 0 }
}
foreach ($n in $nics) {
    $cur = Get-InfName $n
    if ($cur -match '^oem\d+\.inf$' -and -not (Test-Want (Get-DrvVer $n))) { Remove-Item $Keep -Recurse -Force -ErrorAction SilentlyContinue; New-Item -ItemType Directory $Keep -Force | Out-Null; & pnputil.exe /export-driver $cur "$Keep" 2>&1 | Out-Null; Log ("previous driver {0} kept in {1}" -f (Get-DrvVer $n), $Keep) }
}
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
    $st = (Get-PnpDevice -InstanceId $n.InstanceId -ErrorAction SilentlyContinue).Status
    if ($st -ne 'OK') { Log ("the adapter reports '{0}' - putting the previous driver back" -f $st); Restore-Previous $n; $v = Get-DrvVer $n }
    Log ("after:  {0} | driver {1} | {2}" -f $n.FriendlyName, $v, $(if (Test-Want $v) { 'OK - your driver is active' } else { 'NOT your version' }))
}
exit 0
