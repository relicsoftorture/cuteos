<#
    Install-PowerPlans.ps1 - CuteOS
    Imports the bundled Low Latency plan, creates the Desktop plan from it, names both consistently,
    and selects Desktop as the idle/default plan. CuteTool switches to Low Latency while a game runs.
#>
$ErrorActionPreference = 'Stop'
$lowGuid = '77777777-7777-7777-7777-777777777777'
$desktopGuid = '77777777-7777-7777-7777-777777777778'
$pow = Join-Path $PSScriptRoot 'CuteOS_Low_Latency.pow'
$logRoot = Join-Path $env:ProgramData 'PUPPYOS'
$log = Join-Path $logRoot 'powerplans.log'
New-Item -ItemType Directory -Path $logRoot -Force | Out-Null
function Write-Log([string]$message) {
    $line = '{0}  {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $message
    Write-Host $line
    Add-Content -LiteralPath $log -Value $line -Encoding UTF8
}
function Has-Plan([string]$guid) {
    (& powercfg.exe /list 2>&1 | Out-String) -match [regex]::Escape($guid)
}
if (-not (Test-Path -LiteralPath $pow)) { throw "Bundled Low Latency power plan is missing: $pow" }

# Replace the managed Low Latency scheme with the bundled version under the stable GUID CuteTool expects.
if (Has-Plan $lowGuid) { & powercfg.exe /delete $lowGuid | Out-Null }
& powercfg.exe /import $pow $lowGuid
if ($LASTEXITCODE -ne 0 -or -not (Has-Plan $lowGuid)) {
    Write-Log 'The .pow import failed; trying the command-based fallback.'
    $fallback = Join-Path $PSScriptRoot 'CuteOS-PowerPlan.cmd'
    if (-not (Test-Path -LiteralPath $fallback)) { throw 'The .pow import failed and the fallback script is missing.' }
    & cmd.exe /c ('"' + $fallback + '"')
    if ($LASTEXITCODE -ne 0 -or -not (Has-Plan $lowGuid)) { throw 'Both the .pow import and fallback plan creation failed.' }
}
& powercfg.exe /changename $lowGuid 'CuteOS Low Latency' 'CuteOS gaming plan: latency-focused settings'
if ($LASTEXITCODE -ne 0) { throw 'Could not rename the Low Latency power plan.' }
Write-Log 'Imported and named CuteOS Low Latency.'

# Prefer a separately exported Desktop .pow when one is shipped. Otherwise create a distinct
# Desktop scheme from Low Latency; PT-EnsureDesktopPlan applies the built-in desktop CPU policy.
$desktopPow = Join-Path $PSScriptRoot 'CuteOS_Desktop.pow'
if (Test-Path -LiteralPath $desktopPow) {
    if (Has-Plan $desktopGuid) { & powercfg.exe /delete $desktopGuid | Out-Null }
    & powercfg.exe /import $desktopPow $desktopGuid
    if ($LASTEXITCODE -ne 0 -or -not (Has-Plan $desktopGuid)) { throw 'Could not import the bundled CuteOS Desktop power plan.' }
    Write-Log 'Imported bundled CuteOS Desktop .pow.'
} elseif (-not (Has-Plan $desktopGuid)) {
    & powercfg.exe /duplicatescheme $lowGuid $desktopGuid | Out-Null
    if ($LASTEXITCODE -ne 0 -or -not (Has-Plan $desktopGuid)) { throw 'Could not create the CuteOS Desktop power plan.' }
}
& powercfg.exe /changename $desktopGuid 'CuteOS Desktop' 'CuteOS idle plan: quieter CPU behavior outside games'
if ($LASTEXITCODE -ne 0) { throw 'Could not rename the Desktop power plan.' }

$processor = '54533251-82be-4824-96c1-47b60b740d00'
$settings = @(
    @('bc5038f7-23e0-4960-96da-33abaf5935ec', 99),
    @('893dee8e-2bef-41e0-89c6-b55d0929964c', 5),
    @('5d76a2ca-e8c0-402f-a133-2158492d58ad', 0),
    @('36687f9e-e3a5-4dbf-b1dc-15eb381c6863', 60),
    @('36687f9e-e3a5-4dbf-b1dc-15eb381c6864', 80)
)
foreach ($setting in $settings) {
    & powercfg.exe /setacvalueindex $desktopGuid $processor $setting[0] $setting[1] 2>&1 | Out-Null
    & powercfg.exe /setdcvalueindex $desktopGuid $processor $setting[0] $setting[1] 2>&1 | Out-Null
}
& powercfg.exe /setactive $desktopGuid
if ($LASTEXITCODE -ne 0 -or -not ((& powercfg.exe /getactivescheme | Out-String) -match [regex]::Escape($desktopGuid))) {
    throw 'CuteOS Desktop exists but could not be activated as the default plan.'
}
Write-Log 'Both CuteOS power plans are installed; CuteOS Desktop is active by default.'
exit 0
