# Install-Extras.ps1 - installs PawnIO (CPU temperature for PUPPYTOOL), with integrity checks and a log.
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

# ---------------- PawnIO (CPU temperature for PUPPYTOOL's taskbar sensors) ----------------
# 3.32.0: TraySense is no longer installed - its sensors are built into PUPPYTOOL (Tray customization).
# PawnIO is the signed, open-source driver LibreHardwareMonitor uses; PUPPYTOOL only READS the CPU's
# temperature / energy MSRs through it. Official installer, run only when its Authenticode signature is valid.
function Test-PawnIO { return ([bool](Get-Service -Name 'PawnIO' -ErrorAction SilentlyContinue)) -or (Test-Path (Join-Path $env:ProgramFiles 'PawnIO')) }
try {
    # an older PUPPYOS installed TraySense with an all-users Startup shortcut: PUPPYTOOL replaces it
    $lnk = Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\StartUp\TraySense.lnk'
    if (Test-Path $lnk) { Remove-Item $lnk -Force; Log 'old TraySense Startup shortcut removed (PUPPYTOOL shows the sensors now)' }
    if (Test-PawnIO) {
        Log 'PawnIO already installed'
    } else {
        $setup = Join-Path $env:TEMP 'PawnIO_setup.exe'
        if (Get-File 'https://github.com/namazso/PawnIO.Setup/releases/download/2.2.0/PawnIO_setup.exe' $setup) {
            $sig = Get-AuthenticodeSignature $setup
            Log ('PawnIO_setup.exe signature: ' + $sig.Status + ' / ' + $sig.SignerCertificate.Subject)
            if ($sig.Status -eq 'Valid') {
                $p = Start-Process -FilePath $setup -ArgumentList '-install', '-silent' -Wait -PassThru
                Log ('PawnIO setup exit code ' + $p.ExitCode)
            } else { Log 'PawnIO_setup.exe is not validly signed, not run' }
        } else { Log 'PawnIO download failed' }
        if (Test-PawnIO) { Log 'PawnIO installed' }
        else { Log 'PawnIO NOT installed. Fix: PUPPYTOOL > Tray customization > Sensors > Install PawnIO' }
    }
} catch { Log "PawnIO FAILED: $($_.Exception.Message)" }
exit 0
