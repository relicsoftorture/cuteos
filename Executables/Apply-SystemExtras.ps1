<#
    Apply-SystemExtras.ps1 - PUPPYOS
      -Early : runs first (before CuteOS blocks Windows Update):
                 .NET Framework 3.5 (from Windows Update) and reserved storage off.
      -Late  : runs last: component store cleanup (DISM /StartComponentCleanup /ResetBase) -
                 frees several GB; installed updates can no longer be uninstalled.
      -Audio : sound "enhancements" off on every playback and recording device (DisableSysFx),
                 except playback devices Equalizer APO is attached to (PUPPYTOOL footstep EQ).
                 Needs SYSTEM rights (AME has them). The 48 kHz / 24-bit format is not forced:
                 an unsupported format silences a device, so set it once in Sound settings.
    Log: C:\ProgramData\PUPPYOS\system-extras.log
#>
param([switch]$Early, [switch]$Late, [switch]$Audio)
$ErrorActionPreference = 'Continue'
$Root = Join-Path $env:ProgramData 'PUPPYOS'
if (-not (Test-Path $Root)) { New-Item -ItemType Directory -Path $Root -Force | Out-Null }
$LogPath = Join-Path $Root 'system-extras.log'
function Log([string]$m) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
    Write-Host $line
    try { Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8 } catch { }
}
function Run([string]$exe, [string]$a) {
    Log "> $exe $a"
    & $exe $a.Split(' ') 2>&1 | ForEach-Object { if ("$_".Trim()) { Log ('  ' + $_) } }
    Log ("  exit code {0}" -f $LASTEXITCODE)
}

if ($Early) {
    Log '===== early: .NET 3.5, reserved storage ====='
    $state = (Get-WindowsOptionalFeature -Online -FeatureName NetFx3 -ErrorAction SilentlyContinue).State
    if ("$state" -eq 'Enabled') { Log '.NET 3.5 already enabled' }
    else {
        # NetFx3 comes from Windows Update. If WU is blocked (CuteOS, on an already-installed PC), open
        # it just for this and put everything back afterwards.
        $pol = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
        $oldPol = (Get-ItemProperty -Path $pol -Name DoNotConnectToWindowsUpdateInternetLocations -ErrorAction SilentlyContinue).DoNotConnectToWindowsUpdateInternetLocations
        $svc = Get-CimInstance Win32_Service -Filter "Name='wuauserv'" -ErrorAction SilentlyContinue
        $oldStart = if ($svc) { $svc.StartMode } else { $null }
        if ($oldPol -eq 1) { Set-ItemProperty -Path $pol -Name DoNotConnectToWindowsUpdateInternetLocations -Value 0 }
        if ($oldStart -eq 'Disabled') { & sc.exe config wuauserv start= demand | Out-Null }
        & sc.exe start wuauserv 2>&1 | Out-Null
        Run 'dism.exe' '/Online /Enable-Feature /FeatureName:NetFx3 /All /NoRestart /Quiet'
        if ($oldPol -eq 1) { Set-ItemProperty -Path $pol -Name DoNotConnectToWindowsUpdateInternetLocations -Value 1 }
        if ($oldStart -eq 'Disabled') { & sc.exe stop wuauserv 2>&1 | Out-Null; & sc.exe config wuauserv start= disabled | Out-Null; Log 'Windows Update blocked again' }
    }
    Run 'dism.exe' '/Online /Set-ReservedStorageState /State:Disabled /Quiet'
}

if ($Audio) {
    Log '===== audio: enhancements off ====='
    $n = 0
    $eqDevs = @(Get-ChildItem 'HKLM:\SOFTWARE\EqualizerAPO\Child APOs' -ErrorAction SilentlyContinue | ForEach-Object { $_.PSChildName.Trim('{}').ToLower() })
    foreach ($kind in 'Render', 'Capture') {
        $base = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\MMDevices\Audio\$kind"
        foreach ($dev in @(Get-ChildItem -Path $base -ErrorAction SilentlyContinue)) {
            $fx = Join-Path $dev.PSPath 'FxProperties'
            # 3.28.3: leave enhancements on where Equalizer APO (PUPPYTOOL footstep EQ) is attached -
            # it runs as an enhancement, so DisableSysFx would bypass it
            if ($kind -eq 'Render' -and ($eqDevs -contains $dev.PSChildName.Trim('{}').ToLower())) { Log ("  {0}: Equalizer APO attached - left on" -f $dev.PSChildName); continue }
            try {
                if (-not (Test-Path $fx)) { New-Item -Path $fx -Force -ErrorAction Stop | Out-Null }
                # PKEY_AudioEndpoint_Disable_SysFx = {1da5d803-d492-4edd-8c23-e0c0ffee7f0e},5 -> 1
                New-ItemProperty -Path $fx -Name '{1da5d803-d492-4edd-8c23-e0c0ffee7f0e},5' -Value 1 -PropertyType DWord -Force -ErrorAction Stop | Out-Null
                $n++
            } catch { Log ("  {0}: {1}" -f $dev.PSChildName, $_.Exception.Message) }
        }
    }
    Log "enhancements off on $n audio device(s) - takes effect after the reboot"
}

if ($Late) {
    Log '===== late: component cleanup ====='
    Run 'dism.exe' '/Online /Cleanup-Image /StartComponentCleanup /ResetBase /Quiet'
}
exit 0
