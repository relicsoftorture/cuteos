<#
    PUPPYOS-Install-Startup.ps1

    Runs ONCE, at playbook install, from Configuration\puppyos\20-startup.yml. Replaces what
    PUPPYOS-Repair.ps1 used to set up, minus the parts that were removed in 3.6.5:

      1. Cleans up leftovers from earlier PUPPYOS versions (installs on top of an older one):
         the \PUPPYOS\* scheduled tasks and the removed scripts.
      2. Imports the NVIDIA profile once (PUPPYOS-Base.nip). NVIDIA keeps it in the driver, so it
         does not need re-importing at every logon. Capped at 60 s: when the import fails,
         nvidiaProfileInspector shows an error dialog and waits for a click, which would otherwise
         hang the whole install.
      3. Interrupt affinity: removed in 3.9.6 (done with the old taskbar tool). Leftover affinity scripts
         from older PUPPYOS versions are deleted; registry values are not touched.
      4. Puts PUPPYOS-IMOD.bat in the all-users Startup folder, so the xHCI interrupt moderation
         disable runs at every logon (it is a volatile register that resets on power-off).
         UAC is off in this playbook (EnableLUA = 0), so it runs elevated without a prompt.

    TraySense's Startup shortcut is created by Install-Extras.ps1, where TraySense is installed.
    Log: C:\ProgramData\PUPPYOS\install-startup.log
#>
[CmdletBinding()]
param([string]$Root = "$env:ProgramData\PUPPYOS")

$ErrorActionPreference = 'Continue'
if (-not (Test-Path $Root)) { New-Item -ItemType Directory -Path $Root -Force | Out-Null }
$LogPath = Join-Path $Root 'install-startup.log'
function Log([string]$m) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
    Write-Host $line
    try { Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8 } catch { }
}
Log ("===== PUPPYOS-Install-Startup (user={0}) =====" -f $env:USERNAME)

# ------------------------------------------------------------------ 1. leftovers
foreach ($t in '\PUPPYOS\Logon','\PUPPYOS\TraySense','\PUPPYOS\Boot','\PUPPYOS\Startup',
               '\PUPPYOS\AffinityOnce','\PUPPYOS\NicDriverGuard') {
    & schtasks.exe /query /tn $t 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        & schtasks.exe /delete /tn $t /f 2>$null | Out-Null
        Log ("removed old task {0}" -f $t)
    }
}
foreach ($f in 'Fix-Shell.ps1','the old taskbar tool.ps1','Fix-TraySense.ps1','Repair-Taskbar.ps1',
               'PUPPYOS-Repair.ps1','PUPPYOS-Logon.bat','PUPPYOS-Boot.bat','PUPPYOS-Startup.bat',
               'Apply-NicTweaks.ps1','Install-NicDriver.ps1') {
    $p = Join-Path $Root $f
    if (Test-Path -LiteralPath $p) { Remove-Item -LiteralPath $p -Force -ErrorAction SilentlyContinue; Log ("removed old file {0}" -f $f) }
}
$userStartup = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\StartUp'

# ------------------------------------------------------------------ 2. NVIDIA profile, once
$nvpi = Join-Path $Root 'nvidiaProfileInspector.exe'
$nip  = Join-Path $Root 'PUPPYOS-Base.nip'
if ((Test-Path $nvpi) -and (Test-Path $nip)) {
    try {
        $p = Start-Process -FilePath $nvpi -ArgumentList @('-silentImport', ('"{0}"' -f $nip)) -PassThru -WindowStyle Hidden -ErrorAction Stop
        if ($p.WaitForExit(60000)) {
            Log ("NVIDIA profile import finished, exit code {0}" -f $p.ExitCode)
        } else {
            $p | Stop-Process -Force -ErrorAction SilentlyContinue
            Log 'NVIDIA profile import did not finish in 60 s (usually an error dialog) - stopped it. Import PUPPYOS-Base.nip by hand in nvidiaProfileInspector to see the error.'
        }
    } catch { Log ("NVIDIA profile import could not start: {0}" -f $_.Exception.Message) }
} else { Log 'nvidiaProfileInspector or PUPPYOS-Base.nip missing - profile import skipped' }

# ------------------------------------------------------------------ 3. interrupt affinity: not ours any more
foreach ($f in 'Set-InterruptAffinity.ps1','Test-InterruptAffinity.ps1','Test-InterruptAffinity.bat','affinity-applied.flag') {
    $fp = Join-Path $Root $f
    if (Test-Path $fp) { Remove-Item -LiteralPath $fp -Force -ErrorAction SilentlyContinue; Log "removed old $f" }
}

# ------------------------------------------------------------------ 4. IMOD at every logon
$imodBat = Join-Path $Root 'PUPPYOS-IMOD.bat'
if (Test-Path $imodBat) {
    try {
        $w = New-Object -ComObject WScript.Shell
        $lnk = $w.CreateShortcut((Join-Path $userStartup 'PUPPYOS IMOD.lnk'))
        $lnk.TargetPath = $imodBat
        $lnk.WorkingDirectory = $Root
        $lnk.WindowStyle = 7
        $lnk.Description = 'PUPPYOS: disable xHCI interrupt moderation (resets every boot)'
        $lnk.Save()
        Log 'IMOD Startup shortcut created (all users)'
    } catch { Log ("could not create the IMOD shortcut: {0}" -f $_.Exception.Message) }
} else { Log 'PUPPYOS-IMOD.bat missing - IMOD shortcut skipped' }

Log 'done.'
exit 0
