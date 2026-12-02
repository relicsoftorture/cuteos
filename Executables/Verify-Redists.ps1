# Verify-Redists.ps1 - checks the Visual C++ runtimes after the AIO install and repairs the 2015-2026 one if missing.
# Log: %ProgramData%\PUPPYOS\redist-check.log
$ErrorActionPreference = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]3072 } catch {}
$logDir = Join-Path $env:ProgramData 'PUPPYOS'
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$log = Join-Path $logDir 'redist-check.log'
function Log($m) { ('{0} {1}' -f (Get-Date -Format 's'), $m) | Add-Content -Path $log }
function Test-Runtimes {
    $r = [ordered]@{}
    $s64 = Join-Path $env:windir 'System32'; $s32 = Join-Path $env:windir 'SysWOW64'
    $r['2005 x64'] = [bool](Get-ChildItem (Join-Path $env:windir 'WinSxS') -Directory -Filter 'amd64_microsoft.vc80.crt_*')
    $r['2005 x86'] = [bool](Get-ChildItem (Join-Path $env:windir 'WinSxS') -Directory -Filter 'x86_microsoft.vc80.crt_*')
    $r['2008 x64'] = [bool](Get-ChildItem (Join-Path $env:windir 'WinSxS') -Directory -Filter 'amd64_microsoft.vc90.crt_*')
    $r['2008 x86'] = [bool](Get-ChildItem (Join-Path $env:windir 'WinSxS') -Directory -Filter 'x86_microsoft.vc90.crt_*')
    $r['2010 x64'] = Test-Path (Join-Path $s64 'msvcr100.dll'); $r['2010 x86'] = Test-Path (Join-Path $s32 'msvcr100.dll')
    $r['2012 x64'] = Test-Path (Join-Path $s64 'msvcr110.dll'); $r['2012 x86'] = Test-Path (Join-Path $s32 'msvcr110.dll')
    $r['2013 x64'] = Test-Path (Join-Path $s64 'msvcr120.dll'); $r['2013 x86'] = Test-Path (Join-Path $s32 'msvcr120.dll')
    $r['2015-2026 x64'] = Test-Path (Join-Path $s64 'vcruntime140.dll'); $r['2015-2026 x86'] = Test-Path (Join-Path $s32 'vcruntime140.dll')
    return $r
}
$res = Test-Runtimes
$res.GetEnumerator() | ForEach-Object { Log ('{0}: {1}' -f $_.Key, $(if ($_.Value) { 'OK' } else { 'MISSING' })) }
# Fallback: install the Microsoft 2015-2026 redistributables directly if the AIO did not provide them
foreach ($a in @(@('x64', '2015-2026 x64'), @('x86', '2015-2026 x86'))) {
    if (-not $res[$a[1]]) {
        $f = Join-Path $env:TEMP ("vc_redist.{0}.exe" -f $a[0])
        try {
            Invoke-WebRequest -UseBasicParsing -Uri ("https://aka.ms/vc14/vc_redist.{0}.exe" -f $a[0]) -OutFile $f -TimeoutSec 180
            $sig = Get-AuthenticodeSignature $f
            if ($sig.Status -eq 'Valid' -and $sig.SignerCertificate.Subject -like '*Microsoft*') {
                $p = Start-Process -FilePath $f -ArgumentList '/install', '/quiet', '/norestart' -Wait -PassThru
                Log ("fallback {0} installer exit code {1} (0 and 3010 are success, 1638 means a newer one is present)" -f $a[0], $p.ExitCode)
            } else { Log ("fallback {0}: signature check failed ({1}), not run" -f $a[0], $sig.Status) }
        } catch { Log ("fallback {0} failed: {1}" -f $a[0], $_.Exception.Message) }
    }
}
exit 0
