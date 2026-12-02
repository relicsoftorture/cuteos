# PUPPYOS 2.9.0 - interrupt policy reworked

`Set-InterruptAffinity.ps1` rewritten to the requested behaviour.

## Runs once, at install

It is no longer in the recurring boot task. Everything it writes is registry state that survives
reboots, so repeating it is pointless. It now runs as a throwaway `\PUPPYOS\AffinityOnce` task
(LocalSystem, on-demand, no trigger) which is deleted immediately after it completes, and a marker
file plus `-RunOnce` makes a second pass a no-op. `-Again` forces a re-run.

LocalSystem is required, not cosmetic: `HKLM\SYSTEM\CurrentControlSet\Enum` does not reliably grant
Administrators write access.

**The xHCI IMOD disable stays in the boot task.** That one is a volatile MMIO write that resets at
every power cycle, so unlike the affinity values it genuinely has to repeat.

## What it writes now

| | |
|---|---|
| MSI | `MSISupported = 1` on every present PCI device that already has a `MessageSignaledInterruptProperties` key, i.e. whose driver advertises MSI |
| Message limit | `MessageNumberLimit` **deleted**, which is what maxed means - with no cap in the registry the device gets every message it advertises. `-MessageLimit <n>` writes an explicit number instead |
| Priority | `DevicePriority = 3` (IrqPriorityHigh) on every device it touches |
| GPU | `DevicePolicy = 0` (IrqPolicyMachineDefault) and `AssignmentSetOverride` **removed**. No core is reserved for the GPU |
| Mouse / keyboard USB controller | `DevicePolicy = 4` (IrqPolicySpecifiedProcessors), pinned to one P-core. Found by walking the device tree up from each present mouse and keyboard to its PCI host controller, so it follows the ports actually in use |
| Active physical NIC | `DevicePolicy = 4`, pinned to the next P-core |
| Everything else | `DevicePolicy` left untouched. NVMe and SATA usually sit on Spread Messages by driver default and that is not disturbed |

Assignment starts at `-StartCpu` (default 2), leaving CPU 0 and 1 to the system. On this machine -
i7-14700KF with Hyper-Threading off, so CPU 0-7 are the P-cores - that means the USB controller gets
CPU 2 and the NIC gets CPU 3.

`-EnableMsiEverywhere` is opt-in and off by default: forcing `MSISupported` on a device that does not
support MSI can leave it failing to start with code 10.

## Why this ordering matters here

An 8000 Hz mouse generates roughly eight times the interrupt rate of a normal 1000 Hz one, all on its
xHCI controller. Pinning that controller to its own P-core and removing its message cap is worth more
than anything that could have been done to the GPU, which is why leaving the GPU on machine default
costs nothing.

Backups still go to `affinity-backup.json`, now covering the MSI values too, and `-Revert` restores
all of them and clears the marker.

Not live-tested on Windows.
