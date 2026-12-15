# CuteOS Helium installer. Idempotent: skips installation only when a usable executable exists.
$ErrorActionPreference = 'Stop'
$log = Join-Path $env:ProgramData 'PUPPYOS\helium-install.log'
function Write-Log([string]$Message) {
    $line = '[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message
    try { Add-Content -LiteralPath $log -Value $line -Encoding UTF8 } catch {}
}
function Get-HeliumExecutable {
    $paths = @(
        (Join-Path $env:ProgramFiles 'imput\Helium\Application\chrome.exe'),
        (Join-Path \${env:ProgramFiles(x86)} 'imput\Helium\Application\chrome.exe'),
        (Join-Path $env:LOCALAPPDATA 'imput\Helium\Application\chrome.exe'),
        (Join-Path $env:LOCALAPPDATA 'Programs\Helium\Application\chrome.exe')
    )
    foreach ($path in $paths) {
        if ($path -and (Test-Path -LiteralPath $path -PathType Leaf)) { return $path }
    }
    return $null
}

New-Item -ItemType Directory -Path (Split-Path -Parent $log) -Force | Out-Null
$existing = Get-HeliumExecutable
if ($existing) {
    Write-Log ('Helium already installed at {0}; skipping download and installer.' -f $existing)
    exit 0
}

# A stale uninstall registry entry is not proof that the browser is installed.
$uninstallRoots = @(
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
)
$registered = @(
    foreach ($root in $uninstallRoots) {
        Get-ItemProperty -Path $root -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -match '^Helium( Browser)?( |$)' } |
            Select-Object -ExpandProperty DisplayName
    }
)
if ($registered.Count -gt 0) {
    Write-Log ('Found Helium uninstall registry entries but no browser executable; proceeding with repair/install: ' + ($registered -join '; '))
}

try {
    Write-Log 'Helium executable not detected; querying official imputnet/helium-windows releases.'
    $release = Invoke-RestMethod -Uri 'https://api.github.com/repos/imputnet/helium-windows/releases/latest' -Headers @{ 'User-Agent' = 'CuteOS-Installer' } -TimeoutSec 60
    $asset = @($release.assets | Where-Object { $_.name -match '^helium_.*_x64-mini-installer\.exe$' }) | Select-Object -First 1
    if (-not $asset) { throw 'No x64 mini-installer asset found in the latest official release.' }

    $installer = Join-Path $env:TEMP 'Helium-CuteOS-Setup.exe'
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $installer -UseBasicParsing -TimeoutSec 180
    $signature = Get-AuthenticodeSignature -LiteralPath $installer
    if ($signature.Status -ne 'Valid' -or -not $signature.SignerCertificate -or $signature.SignerCertificate.Subject -notmatch 'imput|Helium') {
        Remove-Item -LiteralPath $installer -Force -ErrorAction SilentlyContinue
        throw 'Helium installer signature validation failed; refusing to run it.'
    }
    Write-Log ('Verified installer signature: ' + $signature.SignerCertificate.Subject)
    $proc = Start-Process -FilePath $installer -ArgumentList '--silent --system-level --do-not-launch-chrome' -Wait -PassThru
    Remove-Item -LiteralPath $installer -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2

    $installed = Get-HeliumExecutable
    if (-not $installed) {
        throw ('Helium installer exited with code ' + $proc.ExitCode + ' but no supported Helium executable path was found.')
    }
    Write-Log ('Helium installed and verified at {0} (installer exit {1}).' -f $installed, $proc.ExitCode)
} catch {
    Write-Log ('ERROR: ' + $_.Exception.Message)
    throw
}
