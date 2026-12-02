<#
    Apply-RawAccel.ps1 - PUPPYOS
    Started at every logon by the scheduled task "PUPPYOS Raw Accel". Restores the PUPPYOS curve
    (C:\ProgramData\PUPPYOS\rawaccel-settings.json = curve C unless changed with Use-Curve.bat) over
    Raw Accel's settings.json, waits for the driver, sends it (writer.exe) and logs the result.
    So edits made in the Raw Accel window are undone at the next logon.
    Log: C:\ProgramData\PUPPYOS\rawaccel-apply.log
#>
$dir = Join-Path $env:ProgramFiles 'RawAccel'
$log = Join-Path $env:ProgramData 'PUPPYOS\rawaccel-apply.log'
$master = Join-Path $env:ProgramData 'PUPPYOS\rawaccel-settings.json'
function Log($m) { Add-Content -LiteralPath $log -Value ('{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m) -ErrorAction SilentlyContinue }
for ($i = 0; $i -lt 60; $i++) {
    if ((Get-Service rawaccel -ErrorAction SilentlyContinue).Status -eq 'Running') { break }
    Start-Sleep -Seconds 1
}
if (Test-Path $master) { Copy-Item $master (Join-Path $dir 'settings.json') -Force }
$st = (Get-Service rawaccel -ErrorAction SilentlyContinue).Status
$out = & (Join-Path $dir 'writer.exe') (Join-Path $dir 'settings.json') 2>&1 | Out-String
Log ("user {0} | driver {1} | writer exit {2} | {3}" -f $env:USERNAME, $st, $LASTEXITCODE, ($(if ($out.Trim()) { $out.Trim() -replace '\s+', ' ' } else { 'no output (= applied)' })))
