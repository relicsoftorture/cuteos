# PUPPYOS 2.5.0

## Interrupt affinity, automated

New `Executables\Set-InterruptAffinity.ps1`, copied to `%ProgramData%\PUPPYOS` and run by the
existing `PUPPYOS\Startup` logon task as step 3 (after the NVIDIA profile import and the xHCI IMOD
disable). It detects the P/E core split arithmetically, then pins each target device's interrupts and
DPCs to the first thread of its own P-core, skipping P-core 0.

- Targets by default: the GPU (vendor display adapters only, so it is a no-op until the real driver
  is installed) and the USB host controller the mouse hangs off, resolved by walking the device tree
  up from the HID mouse.
- `-IncludeNic` and `-IncludeAudio` add those, off by default. The NIC is off because the playbook
  already sets RSS and an RSS base CPU can fight an explicit affinity override.
- Writes only `DevicePolicy = 4` and `AssignmentSetOverride` under
  `...\Device Parameters\Interrupt Management\Affinity Policy`, which is what Microsoft's Interrupt
  Affinity Policy Tool writes. Registry only, no kernel driver, so no anti-cheat interaction.
- Previous values are saved to `affinity-backup.json`; `-Revert` restores them. `-DryRun` logs
  without writing. Idempotent: unchanged devices are skipped, so repeated logons are quiet.
- Log: `%ProgramData%\PUPPYOS\affinity.log`.
- On an i7-14700KF this works out to GPU on CPU 2 and the mouse controller on CPU 4.
- This is a heuristic, not a measurement. `Documentation\Interrupt-Affinity.md` covers the
  AutoGpuAffinity benchmarking route for finding the actually-best core.

`PUPPYOS-Startup.bat` control flow fixed: the two IMOD skip paths used to `goto :done`, which would
have jumped past the new step. They now fall through to `:affinity`.

## Taskbar diagnostic

New `Executables\Repair-Taskbar.ps1`, copied to `%ProgramData%\PUPPYOS` but never run automatically.
Reports only unless given a fix switch. Covers the three causes this playbook can create: the
default-checked `removestartmenu` option unregistering `StartMenuExperienceHost`, the CuteOS taskbar
being a feature of a separately-downloaded `the old taskbar tool.exe` that may not have installed, and a
StartAllBack DLL still hooked inside explorer.exe. Also reports the Themes and WpnService start
types, the `StuckRects3` auto-hide bit, the Winlogon shell value and the monitor count.
Switches: `-RestoreStartMenu -ClearAutoHide -ReenableThemes -ReenableWpn -RestartExplorer`.
See `Documentation\Taskbar-Troubleshooting.md`.

## Documentation

- `Documentation\Interrupt-Affinity.md`
- `Documentation\Taskbar-Troubleshooting.md`
- `Documentation\Rig-Notes-14700KF-3060Ti.md` - BIOS microcode 0x12B, XMP, E-cores/HT, Fortnite
  Performance Mode, why Ultra Low Latency is inert in DX12 and Reflex is not, frame capping without
  VRR, USB/polling, display, and the items left unapplied.

No registry values changed in this version. Resizable BAR stays off as requested, and the nvrx
drivers that were flagged as risky (`bam`, `bowser`, `WacomPen`, `acpitime`, `AcpiPmi`) stay out.
Not live-tested on Windows.
