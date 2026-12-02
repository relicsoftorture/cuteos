<#
    Install-DeviceCleanup.ps1 - PUPPYOS

    Device Cleanup Tool by Uwe Sieber (the one Hyyote's guide links), freeware. Downloaded at install
    from the author's own site, extracted to C:\Program Files\DeviceCleanup, with a Start menu
    shortcut. It is NOT run - it removes leftover hidden devices only when you open it and choose to.

    Official page:  https://www.uwe-sieber.de/misc_tools_e.html  (V1.5.1 at the time of writing)
    Download:       https://www.uwe-sieber.de/files/DeviceCleanup_x64.zip
    The SHA-256 and digital-signature status are written to the log so you can check them; they
    could not be pinned in advance (the author's site was not reachable from where this was built).

    Log: C:\ProgramData\PUPPYOS\devicecleanup.log
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Continue'
$Root = Join-Path $env:ProgramData 'PUPPYOS'
if (-not (Test-Path $Root)) { New-Item -ItemType Directory -Path $Root -Force | Out-Null }
$LogPath = Join-Path $Root 'devicecleanup.log'
function Log([string]$m) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
    Write-Host $line
    try { Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8 } catch { }
}
Log '===== Install-DeviceCleanup ====='

$url  = 'https://www.uwe-sieber.de/files/DeviceCleanup_x64.zip'
$dest = Join-Path $env:ProgramFiles 'DeviceCleanup'
$zip  = Join-Path $env:TEMP 'DeviceCleanup_x64.zip'
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing -TimeoutSec 120 -ErrorAction Stop
} catch { Log ('download failed: ' + $_.Exception.Message); exit 0 }
Log ('zip SHA-256: ' + (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLower())

try {
    New-Item -ItemType Directory -Path $dest -Force | Out-Null
    Expand-Archive -LiteralPath $zip -DestinationPath $dest -Force -ErrorAction Stop
} catch { Log ('extract failed: ' + $_.Exception.Message); exit 0 }
Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue

$exe = Get-ChildItem -LiteralPath $dest -Filter 'DeviceCleanup*.exe' -Recurse -File | Select-Object -First 1
if (-not $exe) { Log 'no DeviceCleanup .exe in the zip'; exit 0 }
try {
    $sig = Get-AuthenticodeSignature -LiteralPath $exe.FullName
    Log ("{0}: signature {1} | {2}" -f $exe.Name, $sig.Status, $sig.SignerCertificate.Subject)
} catch { }

try {
    $lnkPath = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\Device Cleanup.lnk'
    $w = New-Object -ComObject WScript.Shell
    $l = $w.CreateShortcut($lnkPath); $l.TargetPath = $exe.FullName; $l.WorkingDirectory = $exe.DirectoryName; $l.Save()
    Log "installed to $dest; Start menu shortcut created"
} catch { Log ('shortcut failed: ' + $_.Exception.Message) }
exit 0
