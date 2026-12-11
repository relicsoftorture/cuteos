<#
    PUPPYOS-GPU.ps1 - run at every logon by PUPPYOS-IMOD.bat (elevated), and once at install.
    The per-adapter NVIDIA values (everything that lives on the display adapter's own class key).
    A clean driver install (NVCleanstall / the CuteTool driver installer) recreates that key, so
    they are re-checked at every logon; a change takes effect after the next reboot.
      DisableDynamicPstate = 1   GPU stays at full clocks (steadier frametimes; more idle power)
      AllowDeepCStates     = 0   no deep GPU idle states (was a fixed \0000 key in 20-tweaks.yml)
      RmDisableHdcp22      = 1   HDCP 2.2 off - protected 4K streams stop working
      RMHdcpKeyglobZero    = 1   (was in Apply-Checklist.ps1)
    The static driver values (preemption, telemetry, scheduler...) are in cuteos\21-gpu.yml.
    (CUDA - Force P2 State = Off is in the NVIDIA profile, PUPPYOS-Base.nip.)
    Undo: delete the values and reboot.
#>
$log = Join-Path $env:ProgramData 'PUPPYOS\gpu.log'
$want = [ordered]@{ 'DisableDynamicPstate' = 1; 'AllowDeepCStates' = 0; 'RmDisableHdcp22' = 1; 'RMHdcpKeyglobZero' = 1 }
$cls = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
foreach ($k in @(Get-ChildItem -Path $cls -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^\d{4}$' })) {
    $p = Get-ItemProperty -Path $k.PSPath -ErrorAction SilentlyContinue
    if ($p.ProviderName -notmatch 'NVIDIA') { continue }
    foreach ($n in $want.Keys) {
        if ($p.$n -eq $want[$n]) { continue }
        try {
            New-ItemProperty -Path $k.PSPath -Name $n -Value $want[$n] -PropertyType DWord -Force -ErrorAction Stop | Out-Null
            Add-Content -LiteralPath $log -Value ('{0}  {1} ({2}): {3}={4} set - active after reboot' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $p.DriverDesc, $k.PSChildName, $n, $want[$n])
        } catch { Add-Content -LiteralPath $log -Value ('{0}  {1}: {2}: {3}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $p.DriverDesc, $n, $_.Exception.Message) }
    }
}
