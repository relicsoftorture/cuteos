<#
    Apply-Network.ps1 - PUPPYOS

    Runs PUPPYOS-Network.bat (your 0._Network.bat, corrected) ONLY once a wired network adapter has
    a working driver and a link. Runs after Vain's own network step, so the .bat's values win where
    the two differ (URO, RSS, RSC).

    At install: waits up to 2 minutes for the wired NIC's driver (no link needed - the .bat only edits the driver's registry key) for a wired adapter with a link. If there is none (no driver
    yet, cable out), nothing is applied to a half-installed adapter: instead an HKLM RunOnce entry
    runs this script once at the next logon with -Deferred, which waits up to 15 minutes for the
    link, applies, re-pins the interrupts, and removes itself (RunOnce entries delete themselves).
    Windows Update cannot replace the NIC driver afterwards - Vain sets
    ExcludeWUDriversInQualityUpdate=1 and SearchOrderConfig=0 - so the values stay.

    Interrupt affinity: PUPPYOS does not pin the NIC (or anything else) - Windows decides.
    -Unpin removes a NIC interrupt / RSS pin left by 3.24.2 or set by hand.

    Fixes made to the original .bat:
      - removed 'pause' (it would wait for a key press and hang the install), color, mode, timeout
      - "**UsoIPv4" typo: the query never matched, so UsoIPv4 was never set
      - TCPUDPChecksumOffloadIPv4 was written without its leading *, so the driver ignored it
      - NetbiosOptions: path had Services\Services and the wrong type (REG_SZ, should be DWORD)
      - TcpAckFrequency / TcpDelAckTicks / TCPNoDelay were written to the parent "Interfaces" key,
        where Windows does not read them; now written to every interface subkey

    Log: C:\ProgramData\PUPPYOS\network.log
#>
[CmdletBinding()]
param(
    [switch]$Deferred,
    [switch]$Unpin
)
$ErrorActionPreference = 'Continue'
$Root = Join-Path $env:ProgramData 'PUPPYOS'
if (-not (Test-Path $Root)) { New-Item -ItemType Directory -Path $Root -Force | Out-Null }
$LogPath = Join-Path $Root 'network.log'
function Log([string]$m) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
    Write-Host $line
    try { Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8 } catch { }
}
Log ("===== Apply-Network (Deferred={0}, user={1}) =====" -f $Deferred, $env:USERNAME)

# the .bat sits next to this script at install, and in ProgramData for the deferred run
$bat = Join-Path $PSScriptRoot 'PUPPYOS-Network.bat'
if (-not (Test-Path $bat)) { $bat = Join-Path $Root 'PUPPYOS-Network.bat' }
if (-not (Test-Path $bat)) { Log 'PUPPYOS-Network.bat not found - nothing done'; exit 0 }

# The .bat only edits the driver's registry key, so what it needs is an installed driver, not a link.
# Readiness = a PCI network device with status OK whose driver key has *SpeedDuplex (a wired NIC).
# This uses PnP and the registry only: in the 3.9.x installs Get-NetAdapter returned nothing on
# this system, so the old link check waited for nothing and deferred every time.
$ClassRoot = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class'
function Get-WiredNics {
    $found = @()
    foreach ($d in @(Get-PnpDevice -Class Net -Status OK -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like 'PCI\*' })) {
        try {
            $drv = (Get-PnpDeviceProperty -InstanceId $d.InstanceId -KeyName 'DEVPKEY_Device_Driver' -ErrorAction Stop).Data
            $key = Join-Path $ClassRoot $drv
            if ((Get-ItemProperty -Path $key -ErrorAction Stop).PSObject.Properties.Name -contains '*SpeedDuplex') {
                $found += [pscustomobject]@{ Name = $d.FriendlyName; InstanceId = $d.InstanceId; Key = $key }
            }
        } catch { }
    }
    return ,$found
}

$wait = if ($Deferred) { 900 } else { 120 }
$deadline = (Get-Date).AddSeconds($wait)
$nics = Get-WiredNics
while (-not $nics.Count -and (Get-Date) -lt $deadline) { Start-Sleep -Seconds 5; $nics = Get-WiredNics }

try { $na = @(Get-NetAdapter -ErrorAction Stop); Log ("(diagnostic) Get-NetAdapter returned {0} adapter(s)" -f $na.Count) } catch { Log ('(diagnostic) Get-NetAdapter failed: ' + $_.Exception.Message) }

if (-not $nics.Count) {
    if ($Deferred) {
        Log 'still no wired network driver after 15 minutes - giving up. Run this script by hand once the network works.'
        exit 0
    }
    $cmd = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}" -Deferred' -f (Join-Path $Root 'Apply-Network.ps1')
    New-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce' -Name 'PUPPYOS Network' -Value $cmd -PropertyType String -Force | Out-Null
    Log 'no wired network driver yet - deferred to the next logon (HKLM RunOnce "PUPPYOS Network")'
    exit 0
}

foreach ($n in $nics) { Log ("adapter: {0} | {1} | {2}" -f $n.Name, $n.InstanceId, $n.Key) }

Log 'running PUPPYOS-Network.bat'
& cmd.exe /c "`"$bat`"" 2>&1 | ForEach-Object { if ("$_".Trim()) { Log ('  ' + $_) } }
Log ("PUPPYOS-Network.bat exit code {0}" -f $LASTEXITCODE)

try { Set-NetOffloadGlobalSetting -PacketCoalescingFilter Disabled -ErrorAction Stop; Log 'packet coalescing filter: disabled' } catch { Log ('packet coalescing filter: ' + $_.Exception.Message) }

# ---- -Unpin: remove a NIC interrupt affinity / RSS CPU pin (PUPPYOS itself never pins)
if ($Unpin) {
    foreach ($n in $nics) {
        $ap = "HKLM:\SYSTEM\CurrentControlSet\Enum\$($n.InstanceId)\Device Parameters\Interrupt Management\Affinity Policy"
        if (Test-Path $ap) { Remove-ItemProperty -Path $ap -Name DevicePolicy, AssignmentSetOverride -ErrorAction SilentlyContinue }
        foreach ($v in '*RssBaseProcNumber', '*RssMaxProcNumber') { Remove-ItemProperty -Path $n.Key -Name $v -ErrorAction SilentlyContinue }
        Log ("{0}: interrupt affinity + RSS CPU pin removed (Windows default after reboot)" -f $n.Name)
    }
}

if ($Deferred) {
    foreach ($n in $nics) { & pnputil.exe /restart-device "$($n.InstanceId)" 2>&1 | ForEach-Object { Log ('  ' + $_) } }
    Log 'done.'
} else {
    Log 'done. Takes effect after the reboot at the end of the install.'
}
exit 0
