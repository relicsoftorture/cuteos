<#
    Install-Afterburner.ps1 - PUPPYOS Manual\Tuning
    Installs MSI Afterburner (signature-checked) + logon task "PUPPYOS Afterburner" (applies profile 1).
    Uses MSIAfterburnerSetup*.zip/.exe from Downloads if you downloaded it by hand.
#>
$ErrorActionPreference = 'Continue'
$Root = Join-Path $env:ProgramData 'PUPPYOS'
if (-not (Test-Path $Root)) { New-Item -ItemType Directory -Path $Root -Force | Out-Null }
$LogPath = Join-Path $Root 'afterburner.log'
function Log([string]$m) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
    Write-Host $line
    try { Add-Content -LiteralPath $LogPath -Value $line -Encoding UTF8 } catch { }
}
Log ("===== Install-QoLApps (user {0}) =====" -f $env:USERNAME)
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

# ---------------------------------------------------------------- 5. MSI Afterburner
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
        $act = New-ScheduledTaskAction -Execute $abExe -Argument '-Profile1' -WorkingDirectory $abDir
        $trg = New-ScheduledTaskTrigger -AtLogOn
        $trg.Delay = 'PT10S'
        $prn = New-ScheduledTaskPrincipal -GroupId 'S-1-5-32-545' -RunLevel Highest
        $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew
        Register-ScheduledTask -TaskName 'PUPPYOS Afterburner' -Action $act -Trigger $trg -Principal $prn -Settings $set -Force | Out-Null
        Log 'scheduled task "PUPPYOS Afterburner" (logon, highest, -Profile1) created'
    } catch { Log ('Afterburner startup task failed: ' + $_.Exception.Message) }
}

if (-not (Test-Path $abExe)) {
    Write-Host ''
    Write-Host 'MSI blocked the automatic download. Your browser is opening the official page:'
    Write-Host 'download the Afterburner zip into Downloads, then run Install-Afterburner.bat again.'
    Start-Process 'https://www.msi.com/Landing/afterburner/graphics-cards'
}
Log 'done.'
Read-Host 'Press Enter to close' | Out-Null
