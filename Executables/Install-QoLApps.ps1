<#
    Install-QoLApps.ps1 - PUPPYOS

    1. Everything (voidtools) - instant file search. Official installer, downloaded at install,
       silent, with the Everything service (indexes NTFS drives without admin prompts) and start at
       logon. Search with the tray icon or the Start menu shortcut.
    2. Discord - official installer (discord.com), silent (-s), per user.
    3. (removed in 3.23: Discord Fixer and the Discord optimizer)
    4. Spotify + SpotX (SpotX-Official) - run.ps1 downloaded fresh from the SpotX GitHub (it updates
       often, so it can't be pinned) and run with: new theme, podcasts and ad-sections off on home,
       Spotify auto-updates blocked, Microsoft Store Spotify removed, outdated Spotify replaced,
       no autostart. Then Spotify prefs: hardware acceleration off (keeps it off the GPU while
       gaming), friend activity off.
       Note: SpotX blocks Spotify ads, which Spotify's terms don't allow - account risk is yours.
    5. MSI Afterburner (download.msi.com) - silent install (/S, may include RivaTuner), signature
       checked (Micro-Star). Scheduled task "CuteOS Afterburner": at every logon, highest
       privileges, runs MSIAfterburner.exe -Profile1, so the GPU tune saved in profile slot 1
       launches and applies at start. Don't also tick "Start with Windows" inside Afterburner.

    6. Steam - official installer (cdn.akamai.steamstatic.com), silent, signature checked (Valve).
    7. Prism Launcher - latest GitHub release setup, silent; checked against the SHA-256 GitHub
       publishes for the file (or a Valid signature).
    8. Notepad++ - latest GitHub release (x64 installer), silent, signature/SHA-256 checked; then the
       CuteOS Notepad++ look: config.xml (dark mode, Draculassi theme) + Draculassi.xml, with the
       free Cascadia Mono font (Microsoft, OFL licence) installed if Windows doesn't have it yet.

    The installers are not bundled (their sites were not reachable when this was built), so each
    one only runs if its digital signature is Valid and from the expected publisher.
    Needs internet; anything that fails is logged and skipped.
    Log: C:\ProgramData\PUPPYOS\qol-apps.log
#>
param([string[]]$Only)   # e.g. -Only steam,prism,notepadpp (CI / re-runs); empty = everything
$ErrorActionPreference = 'Continue'
$Root = Join-Path $env:ProgramData 'PUPPYOS'
if (-not (Test-Path $Root)) { New-Item -ItemType Directory -Path $Root -Force | Out-Null }
$LogPath = Join-Path $Root 'qol-apps.log'
function Log([string]$m) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
    Write-Host $line
    try { Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8 } catch { }
}
Log ("===== Install-QoLApps (user {0}) =====" -f $env:USERNAME)
function Want([string]$n) { return (-not $Only) -or ($Only -contains $n) }
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'

$UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'
function Get-File([string]$url, [string]$name, [string]$referer = '') {
    $out = Join-Path $env:TEMP $name
    $h = @{ 'Accept' = '*/*' }; if ($referer) { $h['Referer'] = $referer }
    try { Invoke-WebRequest -Uri $url -OutFile $out -UseBasicParsing -TimeoutSec 180 -UserAgent $UA -Headers $h -ErrorAction Stop; return $out }
    catch { Log ("download failed ({0}): {1}" -f $url, $_.Exception.Message); return $null }
}
function Test-Signed([string]$file, [string]$publisherPattern) {
    $s = Get-AuthenticodeSignature -LiteralPath $file
    $subj = if ($s.SignerCertificate) { $s.SignerCertificate.Subject } else { '' }
    Log ("signature of {0}: {1} | {2}" -f (Split-Path $file -Leaf), $s.Status, $subj)
    return ($s.Status -eq 'Valid' -and $subj -match $publisherPattern)
}

# ---------------------------------------------------------------- 1. Everything
if (Want 'everything') {
$evDir = Join-Path $env:ProgramFiles 'Everything'
if (Test-Path (Join-Path $evDir 'Everything.exe')) { Log 'Everything already installed' }
else {
    $evUrl = $null
    try {
        $page = (Invoke-WebRequest -Uri 'https://www.voidtools.com/downloads/' -UseBasicParsing -TimeoutSec 60).Content
        $m = [regex]::Match($page, 'Everything-1\.4\.[\d\.]+\.x64-Setup\.exe')
        if ($m.Success) { $evUrl = 'https://www.voidtools.com/' + $m.Value }
    } catch { }
    if (-not $evUrl) { $evUrl = 'https://www.voidtools.com/Everything-1.4.1.1026.x64-Setup.exe' }
    Log "Everything: $evUrl"
    $f = Get-File $evUrl 'Everything-Setup.exe'
    if ($f -and (Test-Signed $f 'voidtools|David Carpenter')) {
        $evArgs = '/S -install-options "-app-data -install-service -install-run-on-system-startup -install-start-menu-shortcuts" /D=' + $evDir
        $p = Start-Process -FilePath $f -ArgumentList $evArgs -PassThru -WindowStyle Hidden
        if ($p.WaitForExit(300000)) { Log ("Everything installer exit code {0}" -f $p.ExitCode) } else { $p | Stop-Process -Force; Log 'Everything installer timed out' }
    } elseif ($f) { Log 'Everything installer signature not as expected - NOT installed' }
    if ($f) { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue }
}

}
# ---------------------------------------------------------------- 2. Discord
if (Want 'discord') {
$dc = Join-Path $env:LOCALAPPDATA 'Discord'
# Keep a healthy existing install. For a broken install, download and verify the official installer
# before stopping Discord or removing any application files. The user's %APPDATA%\\discord profile is preserved.
$existingApp = Get-ChildItem -LiteralPath $dc -Directory -Filter 'app-*' -ErrorAction SilentlyContinue |
    Where-Object { Test-Path (Join-Path $_.FullName 'Discord.exe') } | Select-Object -First 1
$healthy = (Test-Path (Join-Path $dc 'Update.exe')) -and ($null -ne $existingApp)
if ($healthy) {
    Log 'Discord: existing installation is healthy - skipped'
} else {
    $f = Get-File 'https://discord.com/api/downloads/distributions/app/installers/latest?channel=stable&platform=win&arch=x64' 'DiscordSetup.exe'
    if ($f -and (Test-Signed $f 'Discord')) {
        Get-Process Discord, Update -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$dc*" } | Stop-Process -Force -ErrorAction SilentlyContinue
        if (Test-Path -LiteralPath $dc) {
            Remove-Item -LiteralPath $dc -Recurse -Force -ErrorAction SilentlyContinue
            if (Test-Path -LiteralPath $dc) { throw 'Discord: could not remove the broken app directory; refusing to run installer over a partial install' }
            Log 'Discord: removed broken app binaries for a clean repair (user profile preserved)'
        }
        $sqTemp = Join-Path $env:LOCALAPPDATA 'SquirrelTemp'
        if (Test-Path -LiteralPath $sqTemp) { Remove-Item -LiteralPath $sqTemp -Recurse -Force -ErrorAction SilentlyContinue }
        # 3.19: don't wait for the installer to exit - it can hang after installing (seen: 10 min
        # wait, then skipped). Watch for the installed files instead, max 4 minutes, one retry.
        # 3.24.1: the installer and Discord's first-start updater are never killed mid-way any more, and
        # there's no second installer run while Discord is already running - both left Discord in a
        # half-installed state ("InconsistentInstallerState: Attempt to install host that is currently
        # running" at a later start).
        $running = { @(Get-Process Discord, Update -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$dc*" }).Count -gt 0 }
        foreach ($try in 1, 2) {
            if ($try -eq 2) {
                if (& $running) { Log 'Discord: not retrying while the updater is still running'; break }
                if (Test-Path -LiteralPath $dc) {
                    Remove-Item -LiteralPath $dc -Recurse -Force -ErrorAction SilentlyContinue
                    if (Test-Path -LiteralPath $dc) { Log 'Discord: retry skipped because the partial app directory could not be cleared'; break }
                }
                if (Test-Path -LiteralPath $sqTemp) { Remove-Item -LiteralPath $sqTemp -Recurse -Force -ErrorAction SilentlyContinue }
            }
            $p = Start-Process -FilePath $f -ArgumentList @('-s') -PassThru -WindowStyle Hidden
            $ok = $false
            for ($i = 0; $i -lt 120; $i++) {
                Start-Sleep -Seconds 2
                if ((Test-Path (Join-Path $dc 'Update.exe')) -and (Get-ChildItem -LiteralPath $dc -Directory -Filter 'app-*' -ErrorAction SilentlyContinue |
                        Where-Object { Test-Path (Join-Path $_.FullName 'Discord.exe') })) { $ok = $true; break }
                if ($p.HasExited -and $i -gt 15 -and -not (& $running)) { break }
            }
            Log ("Discord install attempt {0}: {1}" -f $try, $(if ($ok) { 'installed' } else { 'NOT finished' }))
            if ($ok) { break }
            if (-not $p.HasExited -and -not (& $running)) { & taskkill.exe /PID $p.Id /T /F 2>&1 | Out-Null }   # truly hung, nothing written yet
        }
        # Discord starts itself after installing and its updater may still be installing the newest
        # version - wait until the real window is up (the "Discord Updater" splash is gone), max 4 min,
        # then close it normally
        for ($i = 0; $i -lt 120; $i++) {
            $main = @(Get-Process Discord -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$dc*" -and $_.MainWindowHandle -ne 0 -and $_.MainWindowTitle -and $_.MainWindowTitle -notlike '*Updater*' })
            if ($main.Count) { break }
            if ($i -gt 30 -and -not (& $running)) { break }
            Start-Sleep -Seconds 2
        }
        Start-Sleep -Seconds 5
        if (& $running) {
            if ($main.Count) { Log 'Discord: first start finished (updater done) - closing it' } else { Log 'Discord: window never appeared - leaving it running' }
            if ($main.Count) {
                Get-Process Discord -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } | ForEach-Object { [void]$_.CloseMainWindow() }
                Start-Sleep -Seconds 5
                Get-Process Discord -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$dc*" } | Stop-Process -Force -ErrorAction SilentlyContinue
            }
        }
    } elseif ($f) { Log 'Discord installer signature not as expected - NOT installed; existing app files were left untouched' }
    if ($f) { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue }
}
}
# ---------------------------------------------------------------- 3. (3.23: Discord Fixer removed)
if (Want 'fixer') {
# Discord keeps its normal desktop shortcut; remove a Fixer left over from an older PUPPYOS
$oldFix = Join-Path $env:LOCALAPPDATA 'Discord\DiscordFixer.exe'
if (Test-Path $oldFix) { Remove-Item $oldFix -Force -ErrorAction SilentlyContinue }
$oldLnk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Discord (Fixer).lnk'
if (Test-Path $oldLnk) { Remove-Item $oldLnk -Force -ErrorAction SilentlyContinue }

}
# ---------------------------------------------------------------- 4. Spotify + SpotX
if (Want 'spotify') {
$spx = Join-Path $env:TEMP 'spotx-run.ps1'
$got = $false
foreach ($u in 'https://raw.githubusercontent.com/SpotX-Official/SpotX/refs/heads/main/run.ps1', 'https://spotx-official.github.io/SpotX/run.ps1') {
    try { Invoke-WebRequest -Uri $u -OutFile $spx -UseBasicParsing -TimeoutSec 60 -ErrorAction Stop; $got = $true; Log "SpotX run.ps1 from $u"; break } catch { Log ("SpotX download failed ({0}): {1}" -f $u, $_.Exception.Message) }
}
if ($got) {
    Log ('SpotX run.ps1 SHA-256 ' + (Get-FileHash -LiteralPath $spx -Algorithm SHA256).Hash.ToLower())
    $sArgs = '-NoProfile -ExecutionPolicy Bypass -File "{0}" -new_theme -podcasts_off -adsections_off -block_update_on -confirm_uninstall_ms_spoti -confirm_spoti_recomended_over -DisableStartup -defender_exclusions_off -no_pause' -f $spx
    $p = Start-Process -FilePath 'powershell.exe' -ArgumentList $sArgs -PassThru -WindowStyle Minimized
    if ($p.WaitForExit(900000)) { Log ("SpotX exit code {0}" -f $p.ExitCode) } else { Log 'SpotX still running after 15 minutes - left running' }
    Get-Process Spotify -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $spx -Force -ErrorAction SilentlyContinue
    # Spotify prefs (key=value file; Spotify keeps unknown lines)
    $prefs = Join-Path $env:APPDATA 'Spotify\prefs'
    if (Test-Path (Join-Path $env:APPDATA 'Spotify\Spotify.exe')) {
        $lines = if (Test-Path $prefs) { [IO.File]::ReadAllLines($prefs) } else { @() }
        $want = [ordered]@{ 'ui.hardware_acceleration' = 'false'; 'ui.show_friend_feed' = 'false'; 'app.autostart-configured' = 'true'; 'app.autostart-mode' = '"off"' }
        foreach ($k in $want.Keys) {
            $lines = @($lines | Where-Object { $_ -notmatch ('^' + [regex]::Escape($k) + '=') })
            $lines += ('{0}={1}' -f $k, $want[$k])
        }
        [IO.File]::WriteAllLines($prefs, $lines, (New-Object Text.UTF8Encoding($false)))
        Log 'Spotify prefs: hardware acceleration off, friend activity off, autostart off'
    } else { Log 'Spotify not found after SpotX - prefs not written' }
}

}
# ---------------------------------------------------------------- 5. MSI Afterburner
if (Want 'afterburner') {
$abDir = Join-Path ${env:ProgramFiles(x86)} 'MSI Afterburner'
$abExe = Join-Path $abDir 'MSIAfterburner.exe'
if (Test-Path $abExe) { Log 'MSI Afterburner already installed' }
else {
    # 1) a setup the user downloaded by hand (Downloads or next to this script), 2) download.msi.com
    $cands = @()
    foreach ($d in (Join-Path $env:USERPROFILE 'Downloads'), $PSScriptRoot) {
        if ($d -and (Test-Path $d)) { $cands += Get-ChildItem $d -File -ErrorAction SilentlyContinue | Where-Object { $_.Name -like 'MSIAfterburnerSetup*' } }
    }
    $z = $null; $local = $cands | Sort-Object LastWriteTime -Descending | Select-Object -First 1
    if ($local) { $z = Join-Path $env:TEMP $local.Name; Copy-Item $local.FullName $z -Force; Log ("Afterburner setup found: {0}" -f $local.FullName) }
    else { $z = Get-File 'https://download.msi.com/uti_exe/vga/MSIAfterburnerSetup.zip' 'MSIAfterburnerSetup.zip' 'https://www.msi.com/Landing/afterburner/graphics-cards' }
    if ($z) {
        $x = Join-Path $env:TEMP ('ab-' + [guid]::NewGuid().ToString('N'))
        try {
            if ($z -match '\.zip$') { Expand-Archive -LiteralPath $z -DestinationPath $x -Force; $setup = Get-ChildItem $x -Filter '*.exe' -Recurse | Select-Object -First 1 }
            else { $setup = Get-Item $z }
            if ($setup -and (Test-Signed $setup.FullName 'Micro-Star|MSI')) {
                $p = Start-Process -FilePath $setup.FullName -ArgumentList '/S' -PassThru -WindowStyle Hidden
                if ($p.WaitForExit(600000)) { Log ("Afterburner installer exit code {0}" -f $p.ExitCode) } else { Log 'Afterburner installer timed out' }
            } else { Log 'Afterburner installer missing or signature not as expected - NOT installed' }
        } catch { Log ('Afterburner: ' + $_.Exception.Message) }
        finally { Remove-Item $x -Recurse -Force -ErrorAction SilentlyContinue; Remove-Item $z -Force -ErrorAction SilentlyContinue }
    } else { Log 'Afterburner: download blocked - get MSIAfterburnerSetup.zip from msi.com/Landing/afterburner into Downloads and run Manual\Tuning\Install-Afterburner.bat' }
}
if (Test-Path $abExe) {
    try {
        if (Get-ScheduledTask -TaskName 'PUPPYOS Afterburner' -ErrorAction SilentlyContinue) {
            Unregister-ScheduledTask -TaskName 'PUPPYOS Afterburner' -Confirm:$false -ErrorAction SilentlyContinue
            Log 'removed legacy PUPPYOS Afterburner task'
        }
        $act = New-ScheduledTaskAction -Execute $abExe -Argument '-Profile1' -WorkingDirectory $abDir
        $trg = New-ScheduledTaskTrigger -AtLogOn
        $trg.Delay = 'PT10S'
        $prn = New-ScheduledTaskPrincipal -GroupId 'S-1-5-32-545' -RunLevel Highest
        $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew
        Register-ScheduledTask -TaskName 'CuteOS Afterburner' -Action $act -Trigger $trg -Principal $prn -Settings $set -Force | Out-Null
        Log 'scheduled task "CuteOS Afterburner" (logon, highest, -Profile1) created'
    } catch { Log ('Afterburner startup task failed: ' + $_.Exception.Message) }
}

}
# ---------------------------------------------------------------- shared: GitHub latest release asset
function Get-GitHubAsset([string]$repo, [string]$pattern, [string]$name) {
    try {
        $rel = Invoke-RestMethod -Uri ("https://api.github.com/repos/{0}/releases/latest" -f $repo) -UseBasicParsing -TimeoutSec 60 -UserAgent $UA -ErrorAction Stop
        $a = @($rel.assets | Where-Object { $_.name -match $pattern }) | Select-Object -First 1
        if (-not $a) { Log ("{0}: no asset matching {1} in {2}" -f $repo, $pattern, $rel.tag_name); return $null }
        Log ("{0} {1}: {2}" -f $repo, $rel.tag_name, $a.name)
        $f = Get-File $a.browser_download_url $name
        if (-not $f) { return $null }
        $want = "$($a.digest)"
        if ($want -match '^sha256:([0-9a-fA-F]{64})$') {
            $got = (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash
            if ($got -ne $Matches[1].ToUpper()) { Log ("{0}: SHA-256 mismatch - NOT used" -f $a.name); Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue; return $null }
            Log ("{0}: SHA-256 matches GitHub" -f $a.name)
            return @{ File = $f; Verified = $true }
        }
        return @{ File = $f; Verified = $false }
    } catch { Log ("{0}: {1}" -f $repo, $_.Exception.Message); return $null }
}
function Run-Installer([string]$label, [string]$file, [string]$arguments) {
    $p = Start-Process -FilePath $file -ArgumentList $arguments -PassThru -WindowStyle Hidden
    if ($p.WaitForExit(600000)) { Log ("{0} installer exit code {1}" -f $label, $p.ExitCode) } else { $p | Stop-Process -Force; Log ("{0} installer timed out" -f $label) }
}

# ---------------------------------------------------------------- 6. Steam
if (Want 'steam') {
$steamExe = Join-Path ${env:ProgramFiles(x86)} 'Steam\steam.exe'
if (Test-Path $steamExe) { Log 'Steam already installed' }
else {
    $f = Get-File 'https://cdn.akamai.steamstatic.com/client/installer/SteamSetup.exe' 'SteamSetup.exe'
    if ($f -and (Test-Signed $f 'Valve')) { Run-Installer 'Steam' $f '/S' }
    elseif ($f) { Log 'Steam installer signature not as expected - NOT installed' }
    if ($f) { Remove-Item -LiteralPath $f -Force -ErrorAction SilentlyContinue }
    Log ("Steam installed: {0}" -f (Test-Path $steamExe))
}

}
# ---------------------------------------------------------------- 7. Prism Launcher
if (Want 'prism') {
$prismExe = @((Join-Path $env:LOCALAPPDATA 'Programs\PrismLauncher\prismlauncher.exe'), (Join-Path $env:ProgramFiles 'PrismLauncher\prismlauncher.exe')) | Where-Object { Test-Path $_ } | Select-Object -First 1
if ($prismExe) { Log "Prism Launcher already installed ($prismExe)" }
else {
    $r = Get-GitHubAsset 'PrismLauncher/PrismLauncher' '^PrismLauncher-Windows-MSVC-Setup-[\d\.]+\.exe$' 'PrismLauncher-Setup.exe'
    if ($r) {
        $ok = $r.Verified -or ((Get-AuthenticodeSignature -LiteralPath $r.File).Status -eq 'Valid')
        if ($ok) { Run-Installer 'Prism Launcher' $r.File '/S' } else { Log 'Prism Launcher: could not verify the download - NOT installed' }
        Remove-Item -LiteralPath $r.File -Force -ErrorAction SilentlyContinue
    }
}

}
# ---------------------------------------------------------------- 8. Notepad++ + CuteOS look
if (Want 'notepadpp') {
$nppDir = Join-Path $env:ProgramFiles 'Notepad++'
if (Test-Path (Join-Path $nppDir 'notepad++.exe')) { Log 'Notepad++ already installed' }
else {
    $r = Get-GitHubAsset 'notepad-plus-plus/notepad-plus-plus' '^npp\.[\d\.]+\.Installer\.x64\.exe$' 'npp-Installer.x64.exe'
    if ($r) {
        $sig = Get-AuthenticodeSignature -LiteralPath $r.File
        $subj = if ($sig.SignerCertificate) { $sig.SignerCertificate.Subject } else { '' }
        if ($r.Verified -or ($sig.Status -eq 'Valid' -and $subj -match 'Notepad\+\+|Don HO')) { Run-Installer 'Notepad++' $r.File '/S' }
        else { Log 'Notepad++: could not verify the download - NOT installed' }
        Remove-Item -LiteralPath $r.File -Force -ErrorAction SilentlyContinue
    }
}
if (Test-Path (Join-Path $nppDir 'notepad++.exe')) {
    # Cascadia Mono for the theme (Windows 11 may already have it)
    $fontDir = Join-Path $env:SystemRoot 'Fonts'
    if (-not (Test-Path (Join-Path $fontDir 'CascadiaMono.ttf'))) {
        $r = Get-GitHubAsset 'microsoft/cascadia-code' '^CascadiaCode-[\d\.]+\.zip$' 'CascadiaCode.zip'
        if ($r -and $r.Verified) {
            $x = Join-Path $env:TEMP 'CascadiaCode'
            try {
                Expand-Archive -LiteralPath $r.File -DestinationPath $x -Force
                $ttf = Get-ChildItem $x -Recurse -Filter 'CascadiaMono.ttf' | Select-Object -First 1
                if ($ttf) {
                    Copy-Item -LiteralPath $ttf.FullName -Destination (Join-Path $fontDir 'CascadiaMono.ttf') -Force
                    New-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts' -Name 'Cascadia Mono (TrueType)' -Value 'CascadiaMono.ttf' -PropertyType String -Force | Out-Null
                    Log 'Cascadia Mono font installed'
                }
            } catch { Log ('Cascadia Mono: ' + $_.Exception.Message) }
            Remove-Item -LiteralPath $r.File, $x -Recurse -Force -ErrorAction SilentlyContinue
        } elseif ($r) { Remove-Item -LiteralPath $r.File -Force -ErrorAction SilentlyContinue; Log 'Cascadia Mono: not verified - skipped (Notepad++ uses its default font)' }
    } else { Log 'Cascadia Mono already present' }
    $src = Join-Path $PSScriptRoot 'NotepadPP'
    if (Test-Path (Join-Path $src 'config.xml')) {
        $cfgDir = Join-Path $env:APPDATA 'Notepad++'
        New-Item -ItemType Directory -Path $cfgDir -Force | Out-Null
        New-Item -ItemType Directory -Path (Join-Path $nppDir 'themes') -Force | Out-Null
        Get-Process 'notepad++' -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
        Copy-Item -LiteralPath (Join-Path $src 'config.xml') -Destination (Join-Path $cfgDir 'config.xml') -Force
        Copy-Item -LiteralPath (Join-Path $src 'Draculassi.xml') -Destination (Join-Path $nppDir 'themes\Draculassi.xml') -Force
        Log 'Notepad++ look applied (config.xml + Draculassi theme)'
    }
}
}

Log 'done.'
exit 0
