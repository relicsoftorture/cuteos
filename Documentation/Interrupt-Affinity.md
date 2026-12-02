# Interrupt affinity (GPU and mouse)

`Executables\Set-InterruptAffinity.ps1`, copied to `%ProgramData%\PUPPYOS` and run by the
`PUPPYOS\Startup` logon task. Log: `%ProgramData%\PUPPYOS\affinity.log`.

## What it does

Windows services most kernel-mode interrupts (ISRs) and their DPCs on CPU 0 by default, which is
also the busiest CPU. The script writes the same two values that Microsoft's Interrupt Affinity
Policy Tool writes, per device:

```
HKLM\SYSTEM\CurrentControlSet\Enum\<InstanceId>\Device Parameters\Interrupt Management\Affinity Policy
    DevicePolicy          = 4        (IrqPolicySpecifiedProcessors)
    AssignmentSetOverride = REG_BINARY, little-endian KAFFINITY bitmask
```

Targets, in order, one physical P-core each:

| Device | How it is found | Default |
|---|---|---|
| GPU | PnP class `Display`, PCI, vendor name matches NVIDIA/AMD/Arc. The Microsoft Basic Display Adapter is skipped, so this is a no-op until the real driver is installed. | on |
| USB controller hosting the mouse | Walks up `DEVPKEY_Device_Parent` from the HID mouse to its PCI host controller. The mouse's interrupt belongs to the controller, not the HID device. | on |
| NIC | first active physical adapter | off (`-IncludeNic`) |
| Audio | first PCI device of class MEDIA | off (`-IncludeAudio`) |

The NIC is off by default on purpose: this playbook already sets RSS, and an RSS base CPU plus an
explicit affinity override can work against each other.

## CPU topology detection

Tier 1, authoritative: `GetLogicalProcessorInformationEx(RelationProcessorCore)` reports each
physical core's `EfficiencyClass` and its logical-processor mask. P-cores carry the highest
EfficiencyClass. This is correct whether Hyper-Threading is on or off, which the earlier arithmetic
method was not.

Tier 2, fallback: `P = threads - cores`, only valid with SMT on.
Tier 3, fallback: low CPU indices, which are the P-cores on Intel hybrid parts.

The script takes the first logical processor of each P-core, skipping P-core 0, because Windows leans
on CPU 0 heavily.

**On this machine (i7-14700KF with Hyper-Threading disabled in BIOS):** 8 P-cores and 12 E-cores over
20 logical processors, so CPU 0-7 are the P-cores and CPU 8-19 are the E-cores. Candidates are
CPU 1-7, giving:

| Device | CPU |
|---|---|
| GPU | 1 |
| USB controller hosting the mouse | 2 |
| NIC (only with `-IncludeNic`) | 3 |
| Audio (only with `-IncludeAudio`) | 4 |

With Hyper-Threading enabled instead, the same code would pick CPU 2, 4, 6, 8 - one per physical
P-core rather than two threads of the same core.

## The honest limitation

This is a heuristic, not a measurement. It guarantees "a P-core that is not core 0", which is a
sound starting point, but it does **not** find the best core. valleyofdoom/PC-Tuning is explicit
that the best CPU for the GPU varies per system and should be found by benchmarking.

To do it properly:

1. Profile where interrupts and DPCs actually land: PUPPYTOOL > Tools > Latency check shows DPC + ISR time per CPU
   (core 0 highlighted) and per driver. `Executables\Tools\xperf-dpcisr.bat` still works if you have the WPT installed.
2. Benchmark GPU affinity per CPU with **AutoGpuAffinity** (amitxv). Its `custom_cpus` option can
   restrict the run to the P-cores, which is what you want here.
3. Set the winner with the bundled `Executables\Tools\GoInterruptPolicy.exe`, or by editing the
   `AssignmentSetOverride` mask above.
4. Verify by watching per-CPU usage while the device is busy.

Keep an ISR and its DPC on the same CPU; splitting them adds inter-processor overhead.

## Reverting

Every previous value is saved to `%ProgramData%\PUPPYOS\affinity-backup.json` before the first
change.

```
powershell -NoProfile -ExecutionPolicy Bypass -File "%ProgramData%\PUPPYOS\Set-InterruptAffinity.ps1" -Revert
```

Then reboot. To stop it being reapplied at logon, delete
`%ProgramData%\PUPPYOS\Set-InterruptAffinity.ps1`.

## Notes

- Changes take effect on the next reboot. Nothing is restarted automatically, because restarting the
  USB controller would drop the mouse mid-run.
- Registry only. No kernel driver is loaded, so this does not interact with Vanguard or EAC. (The
  separate xHCI IMOD step does load RwDrv.sys briefly - that one is the anti-cheat risk, not this.)
- Re-run the script if you move the mouse to a different USB port on a different controller, or
  change GPU. The old policy stays on the old device otherwise.
- If writing fails with Access Denied even when elevated, run it through the bundled MinSudo:
  `MinSudo.exe --TrustedInstaller --NoLogo powershell -NoProfile -ExecutionPolicy Bypass -File ...`
- Not tested on Windows.
