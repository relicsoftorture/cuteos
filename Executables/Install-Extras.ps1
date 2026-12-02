# Install-Extras.ps1 - installs TraySense (and PawnIO), with integrity checks and a log.
# Log: %ProgramData%\PUPPYOS\extras.log   Safe to re-run.
$ErrorActionPreference = 'Stop'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]3072 } catch {}
$logDir = Join-Path $env:ProgramData 'PUPPYOS'
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$log = Join-Path $logDir 'extras.log'
function Log($m) { ('{0} {1}' -f (Get-Date -Format 's'), $m) | Add-Content -Path $log }

# Download with fallbacks: Invoke-WebRequest -> curl.exe -> BITS. Returns $true when the file exists afterwards.
function Get-File($url, $out) {
    for ($i = 1; $i -le 3; $i++) {
        try { Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $out -TimeoutSec 180; if ((Test-Path $out) -and (Get-Item $out).Length -gt 0) { return $true } } catch { Log "IWR try $i failed for ${url}: $($_.Exception.Message)" }
        try { & curl.exe -L --fail --silent --show-error --retry 2 -o $out $url; if ((Test-Path $out) -and (Get-Item $out).Length -gt 0) { return $true } } catch { Log "curl try $i failed for ${url}: $($_.Exception.Message)" }
        try { Start-BitsTransfer -Source $url -Destination $out; if ((Test-Path $out) -and (Get-Item $out).Length -gt 0) { return $true } } catch { Log "BITS try $i failed for ${url}: $($_.Exception.Message)" }
        Start-Sleep -Seconds (3 * $i)
    }
    return $false
}

# ---------------- RWEverything: removed (IMOD now uses xHCIImodDisable.exe, see 10-apps-and-tools.yml) ----------------

# ---------------- TraySense + PawnIO (CPU temperature) ----------------
# Source: the TraySense.exe bundled in this playbook (SHA-256 is logged). If it is missing (e.g. when this script is re-run
# from %ProgramData%\PUPPYOS) the latest GitHub release is downloaded and checked against its .sha256 file.
function Test-PawnIO { return ([bool](Get-Service -Name 'PawnIO' -ErrorAction SilentlyContinue)) -or (Test-Path (Join-Path $env:ProgramFiles 'PawnIO')) }
try {
    $dir = Join-Path $env:ProgramFiles 'TraySense'
    $exe = Join-Path $dir 'TraySense.exe'
    $bundled = Join-Path $PSScriptRoot 'TraySense.exe'
    $src = $null
    if (Test-Path $bundled) {
        $src = $bundled
        Log ('Using bundled TraySense.exe, SHA-256 ' + (Get-FileHash -Path $bundled -Algorithm SHA256).Hash.ToLower())
    } elseif (Test-Path $exe) {
        Log 'No bundled TraySense.exe, keeping the installed one'
    } else {
        $base = 'https://github.com/DMTWEAKS/traysense/releases/latest/download/'
        $tmpExe = Join-Path $env:TEMP 'TraySense.exe'
        $tmpSha = Join-Path $env:TEMP 'TraySense.exe.sha256'
        if (-not (Get-File ($base + 'TraySense.exe') $tmpExe)) { throw 'exe download failed' }
        if (-not (Get-File ($base + 'TraySense.exe.sha256') $tmpSha)) { throw 'sha256 file download failed, not installing an unverified exe' }
        $m = [regex]::Match((Get-Content -Path $tmpSha -Raw), '[0-9a-fA-F]{64}')
        if (-not $m.Success) { throw 'no SHA-256 found in the .sha256 file' }
        $h = (Get-FileHash -Path $tmpExe -Algorithm SHA256).Hash.ToLower()
        if ($h -ne $m.Value.ToLower()) { Remove-Item $tmpExe -Force; throw "SHA-256 mismatch ($h), file discarded" }
        $src = $tmpExe
    }
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    if ($src) {
        Get-Process -Name 'TraySense' -ErrorAction SilentlyContinue | Stop-Process -Force
        Start-Sleep -Seconds 1
        Copy-Item -Path $src -Destination $exe -Force
    }
    # Autostart: a shortcut in the ALL USERS Startup folder. No scheduled task - at apply time AME
    # runs as the machine account, where schtasks /sc onlogon fails with "No mapping between account
    # names and security IDs". UAC is off in this playbook (EnableLUA = 0), so the shortcut runs
    # elevated without a prompt, which TraySense needs for the PawnIO sensor driver.
    try {
        $startup = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\StartUp'
        $w = New-Object -ComObject WScript.Shell
        $lnk = $w.CreateShortcut((Join-Path $startup 'TraySense.lnk'))
        $lnk.TargetPath = $exe
        $lnk.WorkingDirectory = $dir
        $lnk.Save()
        Log "TraySense installed to $dir; Startup shortcut created (all users)"
    } catch { Log ("TraySense installed to $dir; Startup shortcut FAILED: " + $_.Exception.Message) }

    # PawnIO driver (needed for CPU temperature)
    if (Test-PawnIO) {
        Log 'PawnIO already installed'
    } else {
        # 1) TraySense's own installer flow: it downloads PawnIO 2.2.0 from namazso/PawnIO.Setup, checks a built-in SHA-256, runs "-install -silent"
        Start-Process -FilePath $exe -ArgumentList '/install-pawnio' | Out-Null
        for ($i = 0; ($i -lt 40) -and (-not (Test-PawnIO)); $i++) { Start-Sleep -Seconds 3 }
        if (Test-PawnIO) {
            Log 'PawnIO installed via TraySense /install-pawnio'
        } else {
            # 2) Direct fallback: same URL and command line TraySense uses, only run when the Authenticode signature is valid
            Log 'PawnIO not detected after /install-pawnio, trying the direct installer'
            $setup = Join-Path $env:TEMP 'PawnIO_setup.exe'
            if (Get-File 'https://github.com/namazso/PawnIO.Setup/releases/download/2.2.0/PawnIO_setup.exe' $setup) {
                $sig = Get-AuthenticodeSignature $setup
                Log ('PawnIO_setup.exe signature: ' + $sig.Status + ' / ' + $sig.SignerCertificate.Subject)
                if ($sig.Status -eq 'Valid') {
                    $p = Start-Process -FilePath $setup -ArgumentList '-install', '-silent' -Wait -PassThru
                    Log ('PawnIO setup exit code ' + $p.ExitCode)
                } else {
                    Log 'PawnIO_setup.exe is not validly signed, not run'
                }
            } else { Log 'PawnIO direct download failed' }
            if (Test-PawnIO) { Log 'PawnIO installed (direct installer)' }
            else { Log 'PawnIO NOT installed. Fix: right-click the TraySense tray icon > Turn on CPU temperature (it verifies its own checksum)' }
        }
    }
} catch { Log "TraySense FAILED: $($_.Exception.Message)" }
exit 0
