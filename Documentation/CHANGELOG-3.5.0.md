# PUPPYOS 3.5.0 - Hyyote tweak set + PCI bridge interrupt affinity

## New `Configuration\puppyos\13-hyyote-tweaks.yml` - 406 registry values

Taken from Hyyote's `In-depth-Windows-tweaking` and `files-` repos, reimplemented as plain registry
values. 389 are new to PUPPYOS; 17 take over an existing PUPPYOS value.

Highlights: `DisableDynamicPstate = 1`, the GPU scheduler quantum (`SchedulingPolicy = 2`,
`QuantumUnit = 2500`), `RmGpsPsEnablePerCpuCoreDpc = 1`, the kernel scheduler subset
(`DisableThreadBoost`, `KernelThreadPriorityFloor = 15`, `MinimumDpcRate = 100000`,
`EnablePrefetcher = 0`), power (`CsEnabled = 0`, `QosManagesIdleProcessors = 0`,
`DisableSensorWatchdog = 1`), registry-level core parking, the NVIDIA `nvlddmkm` and
`Class\{4D36E968}` value set, and the Tier 2 items (`TdrLevel = 0`, the NVIDIA preemption family,
the undocumented `Rm*` values).

### Kept at the PUPPYOS value, deliberately

Seven values were **not** overwritten:

| Value | PUPPYOS | Hyyote | Why |
|---|---|---|---|
| `Win32PrioritySeparation` | 37 (0x25) | 36 | You chose 0x25 explicitly earlier in this build ("Overwrite with extra"). |
| `SvcHostSplitThresholdInKB` | 3333333333 | 4294967295 | Same - you chose this value explicitly. |
| 5x `Control Panel\Accessibility\*\Flags` | 0 | 2-4198 | PUPPYOS's 0 turns the sticky/filter/toggle-key prompts fully off; Hyyote's values leave parts of them on. Ours is stricter. |

Silently reversing a decision you'd already made would have been the wrong call, so those stayed.

### Not taken

- **bcdedit**, as instructed. CuteOS's boot configuration stands, including `deletevalue
  useplatformtick`, `nx optin` rather than `alwaysoff`, and no `tpmbootentropy forcedisable`.
- **The RWEverything MSR writes.** See below.
- **The HPET patch**, the **Nuke** `wer.dll` stub and the **kernel patch**. See below.

## Interrupt affinity: the PCI-to-PCI bridge

`Set-InterruptAffinity.ps1` now pins the PCI-to-PCI bridge directly above each pinned device to the
**same core** as the device. The bridge raises its own interrupts, and leaving those on a different
core gives back part of what the pinning bought. This was a genuine gap.

Unchanged, as instructed: **GPU stays on machine default** with no core reserved and no bridge
pinned, mouse USB controller on CPU 2, NIC on CPU 3.

On-chipset devices sit directly on the PCI root bus and have no PCI parent; those are skipped and
the log says so. In practice the Realtek NIC is behind a PCIe root port and gains a bridge pin; the
Intel xHCI controller most likely does not.

Not live-tested on Windows.
