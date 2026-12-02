<#
    PUPPYOS-GPU.ps1 - run at every logon by PUPPYOS-IMOD.bat (elevated).
    NVIDIA dynamic P-states off: DisableDynamicPstate = 1 on every NVIDIA display adapter key, so
    the GPU stays at full clocks (steadier frametimes; more heat and power at idle). Done at every
    logon because a clean driver install (NVCleanstall) recreates the key. A change takes effect
    after the next reboot. Undo: delete the value and reboot.
    (CUDA - Force P2 State = Off is in the PUPPYOS NVIDIA profile, PUPPYOS-Base.nip.)
#>
$log = Join-Path $env:ProgramData 'PUPPYOS\gpu.log'
$cls = 'HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}'
foreach ($k in @(Get-ChildItem -Path $cls -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^\d{4}$' })) {
    $p = Get-ItemProperty -Path $k.PSPath -ErrorAction SilentlyContinue
    if ($p.ProviderName -notmatch 'NVIDIA') { continue }
    if ($p.DisableDynamicPstate -ne 1) {
        try {
            New-ItemProperty -Path $k.PSPath -Name DisableDynamicPstate -Value 1 -PropertyType DWord -Force -ErrorAction Stop | Out-Null
            Add-Content -LiteralPath $log -Value ('{0}  {1} ({2}): DisableDynamicPstate=1 set - active after reboot' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $p.DriverDesc, $k.PSChildName)
        } catch { Add-Content -LiteralPath $log -Value ('{0}  {1}: {2}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $p.DriverDesc, $_.Exception.Message) }
    }
}
