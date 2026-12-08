<#
    Set-Wallpaper.ps1 - CuteOS
    Sets C:\Windows\Web\Wallpaper\CuteOS\CuteOS-Wallpaper.png as the desktop wallpaper (Fill) for the
    account running the install, and applies it right away.
    (3.9.0 did this inline in the YAML; AME stripped the quotes around "user32.dll", the C# failed to
    compile and the wallpaper was never applied.)
    Log: C:\ProgramData\PUPPYOS\wallpaper.log
#>
$ErrorActionPreference = 'Stop'
$Root = Join-Path $env:ProgramData 'PUPPYOS'
if (-not (Test-Path $Root)) { New-Item -ItemType Directory -Path $Root -Force | Out-Null }
$LogPath = Join-Path $Root 'wallpaper.log'
function Log([string]$m) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
    Write-Host $line
    try { Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8 } catch { }
}
$p = Join-Path $env:SystemRoot 'Web\Wallpaper\CuteOS\CuteOS-Wallpaper.png'
Log ("user={0} file={1} exists={2}" -f $env:USERNAME, $p, (Test-Path $p))
if (-not (Test-Path -LiteralPath $p)) { Log 'ERROR: wallpaper file missing - cannot apply'; exit 1 }

try {
    $k = 'HKCU:\Control Panel\Desktop'
    Set-ItemProperty -Path $k -Name Wallpaper -Value $p
    Set-ItemProperty -Path $k -Name WallpaperStyle -Value '10'
    Set-ItemProperty -Path $k -Name TileWallpaper -Value '0'

    $src = @'
using System.Runtime.InteropServices;
public static class CuteOSWallpaperNative {
    [DllImport("user32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    public static extern int SystemParametersInfoW(int uAction, int uParam, string lpvParam, int fuWinIni);
}
'@
    if (-not ('CuteOSWallpaperNative' -as [type])) { Add-Type -TypeDefinition $src -ErrorAction Stop }
    $r = [CuteOSWallpaperNative]::SystemParametersInfoW(20, 0, $p, 3)   # SPI_SETDESKWALLPAPER, update ini + broadcast
    if ($r -eq 0) {
        $win32 = [Runtime.InteropServices.Marshal]::GetLastWin32Error()
        throw "SystemParametersInfoW failed (Win32 error $win32)"
    }
    Log 'SUCCESS: wallpaper applied (Fill) and broadcast to the desktop'
} catch {
    Log ('ERROR: wallpaper could not be applied: ' + $_.Exception.Message)
    exit 1
}
exit 0
