# PUPPYOS 3.6.2 - fixes the stalling desktop

**If your system is currently stalling, do not reinstall the playbook first. Run
`PUPPYOS-Rescue.bat` and reboot.** Removing a line from the playbook does not un-write the
registry value it already wrote - 3.6.2 stops *setting* the bad values, but the ones 3.6.0/3.6.1
already applied are still on the machine. The rescue script actively reverts them.

## Root cause

CuteOS sets `HwSchMode = 2` in `base\08-tweaks.yml`, which turns on **Hardware Accelerated GPU
Scheduling**. The Opline NVIDIA set I added in 3.6.0 turned GPU preemption **off** at both levels:

```
HKLM\SYSTEM\CurrentControlSet\Control\GraphicsDrivers\Scheduler\EnablePreemption = 0
HKLM\SYSTEM\CurrentControlSet\Services\nvlddmkm\DisablePreemption               = 1   (+8 more)
```

With HAGS on, the GPU scheduler timeslices between contexts by preempting them. Take preemption
away and a context runs to completion once it starts, so DWM (the desktop compositor) and every
GPU-accelerated app queue behind whatever is already running. Loading a page submits a big batch
of GPU work and the whole desktop stalls until it finishes. That is the "freezes a bit, can
barely click anything" symptom, and it tracks exactly: 3.5.0 was fine, 3.6.0 was not.

`DisableWriteCombining = 1` compounded it. Write-combining is what makes CPU writes into
GPU-mapped memory efficient; without it every such write is uncached. Chromium and Electron apps
upload buffers constantly, which is why **Discord and Helium** were hit hardest and could fail to
start at all when their GPU process timed out.

There is a second, subtler half. `10-extra-tweaks.yml` has always set
`Scheduler\EnablePreemption = 0`, but in 3.5.0 `13-hyyote-tweaks.yml` ran later and overrode it
with `1` - so **1 was the effective value all along**. The 3.6.1 conflict cleanup removed that
override as a "silently conflicting value", which left extra's `0` effective even after Opline's
line was gone. 3.6.2 restores `1` explicitly, with a comment, so it is no longer accidental.

## Changed

- **Preemption back on** - all 9 `nvlddmkm` values restored to the 3.5.0 settings, and
  `Scheduler\EnablePreemption = 1` set explicitly as a documented override of extra's 0.
- **Dropped 10 lines** from `14-opline-tweaks.yml` as non-default and unjustified here:
  `DisableWriteCombining`, `ComputePreemption`, `RmGpsPsEnablePerCpuCoreDpc` (x3),
  `PowerSaverHsyncOn`, `EnableTiledDisplay`, `AdaptiveShadingLevel` (reduces image quality),
  `DmaRemappingCompatible`, `AllowDeepCStates`. NVIDIA telemetry off is kept - that part was fine.
- **Bridge pinning is now opt-in** (`-PinBridges`, default off) in `Set-InterruptAffinity.ps1`.
  It had pinned a **PCI Express Root Port to CPU 4**. A root port is not a dedicated bridge for one
  device - on Z790 it can carry the NIC, NVMe and more - so pinning its interrupts to one core
  funnels everything behind it onto that core. Hyyote's advice applies to a discrete GPU on its own
  x16 bridge, and the GPU is on machine default here anyway, so it gained nothing.
- **`Apply-NicTweaks.ps1` default `-StartCpu` 3 -> 2.** My bug: it passed 3 through to
  `Set-InterruptAffinity.ps1`, which then allocated **mouse -> CPU 3, NIC -> CPU 4** instead of the
  mouse -> 2, NIC -> 3 you asked for. Visible in `affinity.log` at 23:43.
- 3 duplicate registry lines removed from `14-opline-tweaks.yml`.
- `PUPPYOS-Rescue.ps1` / `.bat` ship with the playbook and are copied to `C:\ProgramData\PUPPYOS`.

2587 actions, all YAML parses, one intentional documented conflict (`fDenyTSConnections`).

## PUPPYOS-Rescue

Double-click `PUPPYOS-Rescue.bat` (it elevates itself), or:

```
powershell -NoProfile -ExecutionPolicy Bypass -File PUPPYOS-Rescue.ps1
```

All four stages run by default. Everything it changes is backed up to
`C:\ProgramData\PUPPYOS\rescue-backup-<timestamp>.json`, undoable with `-Restore <file>`.

| stage | what it does |
|---|---|
| `-Gpu` | restores preemption, drops the Opline NVIDIA extras, checks `TdrDelay >= 8`. **Try this alone first** - it is the prime suspect. |
| `-Interrupts` | strips every `Affinity Policy` and `MessageSignaledInterruptProperties` override back to Windows defaults: the forced `MSISupported`, the `MessageNumberLimit` caps, `DevicePriority=High` on all 14 devices, and the root-port pin. Also clears the mouse/NIC pins - re-pin with `Set-InterruptAffinity.ps1 -Again -StartCpu 2`. |
| `-Services` | re-enables `Themes` and `WpnService` (shell appearance, notification area), both of which `taskbar.log` flagged as disabled. |
| `-Diagnose` | hunts the repeating "system cannot find the file specified". |

Extra switches: `-WhatIfOnly` (change nothing, just report), `-DisableHags` (also set
`HwSchMode = 1`, a second independent lever if stalls persist), `-FixBroken` (delete the dead
autostart entries `-Diagnose` lists).

## The repeating "cannot find the file specified"

Same error number as Discord's "os error 2" - `ERROR_FILE_NOT_FOUND` / `0x80070002`. `-Diagnose`
checks all Run/RunOnce keys in 5 hives, both Startup folders (resolving `.lnk` targets), all 6
`\PUPPYOS\*` scheduled tasks, `Winlogon\Shell`, and the last 6 hours of the Application log, then
lists every target that does not exist.

The leading candidate is already visible in your `taskbar.log`:

```
[WARN] Start menu package (StartMenuExperienceHost) is NOT registered.
[WARN] Files are gone from C:\Windows\SystemApps\Microsoft.Windows.StartMenuExperienceHost_cw5n1h2txyewy
```

Explorer relaunches that package on Start/taskbar interaction and fails with exactly this error
each time. The CuteOS debloat deleted the files, and it cannot be re-registered - it needs an
in-place repair install (`setup.exe /auto upgrade`) or a reinstall with the `removestartmenu`
option unchecked. Run `-Diagnose` and send me `rescue.log` to confirm before you do that.

## NIC driver folder

`Executables\NicDriver\` is optional and empty by default. If Windows already gets your Realtek
driver, leave it empty - `nic-driver.log` logs "no .inf, nothing to install" and moves on.
It exists only so the driver *can* be installed before the tweaks when you want a specific
version, because a driver install resets the NIC tweaks. `\PUPPYOS\NicDriverGuard` re-applies them
after any driver install either way, so nothing is lost by ignoring the folder.

## Not yet explained

The NVIDIA Profile Inspector import error is most likely a **symptom** - `-silentImport` talks to
the driver through NVAPI, and the driver was in the broken state. Retest after the rescue and a
reboot. If it still fails, send me the exact wording.
