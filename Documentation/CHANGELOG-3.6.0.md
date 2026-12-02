# PUPPYOS 3.6.0

Adds the Opline Software Pro selections as `Configuration/puppyos/14-opline-tweaks.yml`
(88 actions: 85 registry values + 3 service changes).

The Opline batch file itself is **not** run. Its line 7 downloads an unsigned executable from a
third-party repo (`Smolich404/DownloadFilesToOpline`) into `C:\Windows\System32` with no hash or
signature check, before the menu even draws. Every value below was read out of the script and
reimplemented as a plain registry/service action.

## NVIDIA - Opline's values win (your call)

The 9 `nvlddmkm` preemption values are now **off**, which is the opposite of what 3.5.0 shipped:

| value | 3.5.0 (Hyyote) | 3.6.0 (Opline) |
|---|---|---|
| `DisablePreemption` | 0 | **1** |
| `DisableCudaContextPreemption` | 0 | **1** |
| `DisablePreemptionOnS3S4` | 0 | **1** |
| `EnableCEPreemption` | 1 | **0** |
| `EnableMidGfxPreemption` | 1 | **0** |
| `EnableMidGfxPreemptionVGPU` | 1 | **0** |
| `EnableMidBufferPreemption` | 1 | **0** |
| `EnableMidBufferPreemptionForHighTDRTimeout` | 1 | **0** |
| `EnableAsyncMidBufferPreemption` | 1 | **0** |

Those 9 lines were **removed from `13-hyyote-tweaks.yml`** rather than left to be overwritten by
file order, so there is one source of truth. 13-hyyote went 407 -> 398 actions.

`HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler\EnablePreemption` was flipped
**1 -> 0** to match. Leaving the Windows-level scheduler preempting while the driver refuses to be
preempted is the half-and-half state worth avoiding.

Also added: 14 further NVIDIA registry values and NVIDIA telemetry off (7 values +
`NvTelemetryContainer` service disabled).

## Everything else - non-conflicting values only

| section | added |
|---|---|
| Mouse + keyboard "MAX" preset | 25 values |
| Bluetooth off | 16 values |
| Print spooler / fax off | 7 values |
| Network discovery off | 6 values |
| Wi-Fi off | `WlanSvc` + `vwififlt` disabled |

NIC interrupt affinity is unchanged - still pinned to CPU 3. Opline's RSS values were not taken.

## Not shipped

- `HKLM\...\NVTweak\Devices\509901423-0\Color\NvCplUseColorCorrection` - that device id is the
  script author's own GPU. It would create a dead key on your 3060 Ti.
- 4 mouse/keyboard values that conflict with PUPPYOS, kept at PUPPYOS values:
  `SmoothMouseXCurve`, `SmoothMouseYCurve`, `MouseHoverTime` (ours 8, Opline 100),
  `InitialKeyboardIndicators` (ours 2, Opline 0).
- `eventlog`, `NlaSvc`, `netprofm` - Opline disables these inside its "Disable Wi-Fi" menu. None of
  them is Wi-Fi. Windows Event Log is a declared dependency of a long list of services and of the
  kernel-mode anti-cheat logging path; `NlaSvc`/`netprofm` are how Windows Firewall selects the
  public/private profile.

## Still inconsistent, left alone pending your call

`13-hyyote-tweaks.yml` still sets two preemption-enabling values that Opline does not cover:

- `nvlddmkm\EnableSCGMidBufferPreemption = 1`
- `nvlddmkm\PerfAnalyzeMidBufferPreemption = 1`

Flip both to 0 if you want the preemption-off doctrine to be complete.

## Verification

All 23 YAML files parse. 2612 actions total. Zero remaining cross-file value conflicts.
