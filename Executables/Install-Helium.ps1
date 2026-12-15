# CuteOS Helium installer. Idempotent: never downloads or runs the installer when Helium is present.
$ErrorActionPreference = 'Stop'
$log = Join-Path $env:ProgramData 'PUPPYOS\helium-install.log'
function Write-Log([string]$Message) {
    $line = '[{0}] {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $Message
    try { Add-Content -LiteralPath $log -Value $line -Encoding UTF8 } catch {}
}
$exeCandidates = @(
    (Join-Path $env:ProgramFiles 'imput\Helium\Application\chrome.exe'),
    (Join-Path ${env:ProgramFiles(x86)} 'imput\Helium\Application\chrome.exe'),
    (Join-Path $env:LOCALAPPDATA 'Programs\Helium\Application\chrome.exe')
) | Where-Object { $_ -and (Test-Path -LiteralPath $_) }
$uninstallRoots = @(
    'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
    'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*'
)
$registered = foreach ($root in $uninstallRoots) {
    Get-ItemProperty -Path $root -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -match '^Helium( Browser)?( |$)' }
}
if ($exeCandidates.Count -gt 0 -or $registered) {
    Write-Log ('Helium already installed; skipping. ' + ($exeCandidates -join '; '))
    exit 0
}
try {
    Write-Log 'Helium not detected; querying official imputnet/helium-windows releases.'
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
    $installed = Test-Path -LiteralPath (Join-Path $env:ProgramFiles 'imput\Helium\Application\chrome.exe')
    if (-not $installed) { throw ('Helium installer exited with code ' + $proc.ExitCode + ' but the expected application was not found.') }
    Write-Log 'Helium installed and verified.'
} catch {
    Write-Log ('ERROR: ' + $_.Exception.Message)
    throw
}
