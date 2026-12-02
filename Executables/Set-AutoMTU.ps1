<#
    Set-AutoMTU.ps1 - PUPPYOS

    Finds the largest packet that reaches the internet without fragmenting and sets the MTU of the
    interface that carries the default route to it (same method as ShimmerOS nic.bat: ping 1.1.1.1
    with "don't fragment", binary search of the payload 1200-1472, MTU = payload + 28).

    On a normal Ethernet line the result is 1500 = the Windows default, so nothing changes. It only
    matters on PPPoE (1492), some fibre/VPN setups, where a too-big MTU causes fragmentation.

    Runs once at the first logon after the install (HKLM RunOnce "PUPPYOS MTU"); it waits up to
    5 minutes for the internet. Safe to run again by hand at any time (as admin).
    Changes nothing if 1.1.1.1 doesn't answer, or if the result is below 1280 (IPv6 minimum).
    Undo: netsh interface ipv4 set subinterface <index> mtu=1500 store=persistent

    Log: C:\ProgramData\PUPPYOS\mtu.log
#>
$ErrorActionPreference = 'Continue'
$Root = Join-Path $env:ProgramData 'PUPPYOS'
if (-not (Test-Path $Root)) { New-Item -ItemType Directory -Path $Root -Force | Out-Null }
$LogPath = Join-Path $Root 'mtu.log'
function Log([string]$m) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
    Write-Host $line
    try { Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8 } catch { }
}
Log '===== Set-AutoMTU ====='
$target = '1.1.1.1'

# "TTL=" is in a reply line in every Windows language; a fragmentation error has none.
function Test-Size([int]$payload) {
    $o = & ping.exe -n 1 -w 1500 -f -l $payload $target 2>&1 | Out-String
    return ($o -match 'TTL=')
}

$deadline = (Get-Date).AddMinutes(5)
while (-not (Test-Size 64)) {
    if ((Get-Date) -gt $deadline) { Log "$target not reachable after 5 minutes - MTU not changed"; exit 0 }
    Start-Sleep -Seconds 10
}

$lo = 1200; $hi = 1472
if (Test-Size $hi) { $best = $hi }
else {
    if (-not (Test-Size $lo)) { Log "even $lo bytes fragment - MTU not changed"; exit 0 }
    while ($hi - $lo -gt 1) {
        $mid = [int](($lo + $hi) / 2)
        if (Test-Size $mid) { $lo = $mid } else { $hi = $mid }
    }
    $best = $lo
}
$mtu = $best + 28
Log "largest unfragmented payload $best -> MTU $mtu"
if ($mtu -lt 1280) { Log 'below 1280 - MTU not changed'; exit 0 }

# Interface of the default route (CIM, not Get-NetAdapter: that returned nothing on this system)
$route = Get-CimInstance -ClassName Win32_IP4RouteTable -Filter "Destination='0.0.0.0'" -ErrorAction SilentlyContinue |
    Sort-Object Metric1 | Select-Object -First 1
if (-not $route) { Log 'no default route found - MTU not changed'; exit 0 }
$idx = $route.InterfaceIndex
Log "default route interface index $idx"

& netsh.exe interface ipv4 set subinterface $idx mtu=$mtu store=persistent 2>&1 | ForEach-Object { if ("$_".Trim()) { Log ('  ' + $_) } }
Log ("netsh exit code {0}" -f $LASTEXITCODE)
& netsh.exe interface ipv4 show subinterfaces 2>&1 | ForEach-Object { if ("$_".Trim()) { Log ('  ' + $_) } }
Log 'done.'
exit 0
