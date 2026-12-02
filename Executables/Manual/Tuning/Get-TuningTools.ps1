<#
    Get-TuningTools.ps1 - PUPPYOS Manual\Tuning
    Downloads the tuning tools from their official sources into the "Tools" folder next to this
    script. Nothing is installed, nothing runs. Needs internet. Log: Tools\download.log

      HWiNFO64 (portable)  hwinfo.com              sensors: Vcore, temps, power, RAM timings/SPD
      TestMem5 (CoolCmd)   github.com/CoolCmd      RAM stability test (configs included)
      7zr.exe              7-zip.org               only to unpack TestMem5.7z
      y-cruncher           github.com/Mysticial    RAM/IMC stability test (VT3)
      Cinebench R23        installer.maxon.net     one score before/after the undervolt
      memtest_vulkan       github.com/GpuZelenograd  GPU VRAM stability test (memory overclock)
      Unigine Superposition unigine.com            free GPU benchmark/stress (core overclock / undervolt)

    Not bundled in the playbook: their licenses don't allow redistribution, and they update often.
    Close all of them before starting Valorant/Fortnite (anti-cheat).
#>
$ErrorActionPreference = 'Continue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$ProgressPreference = 'SilentlyContinue'
$T = Join-Path $PSScriptRoot 'Tools'
New-Item -ItemType Directory -Path $T -Force | Out-Null
$log = Join-Path $T 'download.log'
function Log($m) { $l = '{0}  {1}' -f (Get-Date -Format 'HH:mm:ss'), $m; Write-Host $l; Add-Content -LiteralPath $log -Value $l }
$UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36'
function Get($url, $file, $referer = '') {
    $h = @{ 'Accept' = '*/*' }; if ($referer) { $h['Referer'] = $referer }
    try { Invoke-WebRequest -Uri $url -OutFile $file -UseBasicParsing -TimeoutSec 600 -UserAgent $UA -Headers $h -ErrorAction Stop
          Log ("ok  {0}  sha256 {1}" -f (Split-Path $file -Leaf), (Get-FileHash $file).Hash.ToLower()); return $true }
    catch { Log ("FAILED {0}: {1}" -f $url, $_.Exception.Message); return $false }
}
function Sig($file, $pattern) {
    $s = Get-AuthenticodeSignature -LiteralPath $file
    $subj = if ($s.SignerCertificate) { $s.SignerCertificate.Subject } else { '' }
    Log ("signature {0}: {1} {2}" -f (Split-Path $file -Leaf), $s.Status, $subj)
    return ($s.Status -eq 'Valid' -and $subj -match $pattern)
}
Log '===== Get-TuningTools ====='

# HWiNFO portable: newest hwi_###.zip from the download page (browser headers, the site blocks scripts
# without them); fallback: SourceForge "latest" (signed installer)
$hw = $null
try { $p = (Invoke-WebRequest 'https://www.hwinfo.com/download/' -UseBasicParsing -TimeoutSec 60 -UserAgent $UA).Content
      $m = [regex]::Matches($p, 'hwi_?\d+\.zip') | Select-Object -Last 1; if ($m) { $hw = $m.Value } } catch { }
$okHw = $false
if ($hw) {
    $z = Join-Path $T $hw
    if (Get ("https://www.hwinfo.com/files/$hw") $z 'https://www.hwinfo.com/download/') {
        Expand-Archive $z (Join-Path $T 'HWiNFO') -Force; Remove-Item $z; $okHw = $true
        $exe = Get-ChildItem (Join-Path $T 'HWiNFO') -Filter 'HWiNFO64.exe' -Recurse | Select-Object -First 1
        if ($exe -and -not (Sig $exe.FullName 'Martin Mal|REALiX')) { Log 'HWiNFO signature NOT as expected - deleting'; Remove-Item (Join-Path $T 'HWiNFO') -Recurse -Force; $okHw = $false }
    }
}
if (-not $okHw) {
    $hi = Join-Path $T 'HWiNFO-Setup.exe'
    if (Get 'https://sourceforge.net/projects/hwinfo/files/latest/download' $hi) {
        if (Sig $hi 'Martin Mal|REALiX') { Log 'HWiNFO installer downloaded (SourceForge) - run HWiNFO-Setup.exe to install' }
        else { Log 'HWiNFO (SourceForge) signature NOT as expected - deleting'; Remove-Item $hi -Force; Start-Process 'https://www.hwinfo.com/download/' }
    } else { Start-Process 'https://www.hwinfo.com/download/' }
}

# 7zr + TestMem5
$7z = Join-Path $T '7zr.exe'
if (Get 'https://www.7-zip.org/a/7zr.exe' $7z) {   # 7zr.exe is unsigned; hash is logged
    $tm = Join-Path $T 'TestMem5.7z'
    if (Get 'https://github.com/CoolCmd/TestMem5/releases/latest/download/TestMem5.7z' $tm) {
        & $7z x $tm ('-o' + (Join-Path $T 'TestMem5')) -y | Out-Null; Log ("TestMem5 unpacked (7zr exit {0})" -f $LASTEXITCODE); Remove-Item $tm
    }
}

# y-cruncher: latest GitHub release, Windows zip
try {
    $r = Invoke-RestMethod 'https://api.github.com/repos/Mysticial/y-cruncher/releases/latest' -TimeoutSec 60
    $a = $r.assets | Where-Object { $_.name -match 'win.*\.zip$|\.zip$' -and $_.name -notmatch 'linux|static' } | Select-Object -First 1
    if ($a) { $yz = Join-Path $T $a.name
              if (Get $a.browser_download_url $yz) { Expand-Archive $yz (Join-Path $T 'y-cruncher') -Force; Remove-Item $yz; Log ("y-cruncher {0}" -f $r.tag_name) } }
    else { Log 'y-cruncher: no Windows zip in the latest release' }
} catch { Log ('y-cruncher: ' + $_.Exception.Message) }

# Cinebench R23
$cz = Join-Path $T 'CinebenchR23.zip'
if (Get 'https://installer.maxon.net/cinebench/CinebenchR23.zip' $cz) {
    Expand-Archive $cz (Join-Path $T 'Cinebench R23') -Force; Remove-Item $cz
    $exe = Get-ChildItem (Join-Path $T 'Cinebench R23') -Filter 'Cinebench.exe' -Recurse | Select-Object -First 1
    if ($exe) { [void](Sig $exe.FullName 'Maxon') }
}


# memtest_vulkan: latest GitHub release, Windows asset
try {
    $r = Invoke-RestMethod 'https://api.github.com/repos/GpuZelenograd/memtest_vulkan/releases/latest' -TimeoutSec 60
    $a = @($r.assets | Where-Object { $_.name -match '\.exe$' }) + @($r.assets | Where-Object { $_.name -match 'win' }) + @($r.assets | Where-Object { $_.name -match '\.zip$' -and $_.name -notmatch 'linux|aarch|arm' }) | Select-Object -First 1
    Log ('memtest_vulkan assets: ' + (($r.assets | ForEach-Object name) -join ', '))
    if ($a) { $f = Join-Path $T $a.name
              if (Get $a.browser_download_url $f) {
                  $d = Join-Path $T 'memtest_vulkan'; New-Item -ItemType Directory $d -Force | Out-Null
                  if ($f -match '\.zip$') { Expand-Archive $f $d -Force; Remove-Item $f } else { Move-Item $f $d -Force }
                  Log ("memtest_vulkan {0}" -f $r.tag_name) } }
    else { Log 'memtest_vulkan: no Windows asset in the latest release' }
} catch { Log ('memtest_vulkan: ' + $_.Exception.Message) }

# Unigine Superposition (free) - installer only, not run
$su = Join-Path $T 'Unigine_Superposition-1.1.exe'
if (Get 'https://assets.unigine.com/d/Unigine_Superposition-1.1.exe' $su) {
    if (-not (Sig $su 'UNIGINE|Unigine')) { Log 'Superposition signature NOT as expected - deleting'; Remove-Item $su -Force }
}

Get-ChildItem $T -Recurse -File | Unblock-File
Log 'done - anything FAILED above: download it from the site in the log line by hand.'
Start-Process explorer.exe "`"$T`""
Read-Host 'Press Enter to close' | Out-Null
