# PUPPYOS 2.6.0

## Interrupt affinity now detects topology instead of assuming SMT

`Set-InterruptAffinity.ps1` previously derived the P/E core split from `P = threads - cores`, which
only works with Hyper-Threading on. This machine has HT **disabled** in BIOS, so that path could not
have worked.

It now calls `GetLogicalProcessorInformationEx(RelationProcessorCore)` and reads each physical core's
`EfficiencyClass` and logical-processor mask, which is correct either way. The arithmetic method is
kept as a second fallback and low CPU indices as a third; the log says which tier was used.

On this rig (8 P-cores + 12 E-cores, HT off, 20 logical processors, CPU 0-7 = P) the result is
GPU -> CPU 1 and the mouse's USB controller -> CPU 2. With HT on the same code picks CPU 2 and 4.

Also: masks are handled as `[int64]` so the earlier `[uint64]` cast cannot throw, and only processor
group 0 is considered, since `AssignmentSetOverride` is group-relative.

## StartAllBack replaced by the CuteOS taskbar, automatically

New `Executables\the old taskbar tool.ps1`, run by the `PUPPYOS\Startup` logon task as step 4.

Order is deliberate and gated:

1. Find `the old taskbar tool.exe` (searches `%ProgramFiles%\cuteos`, the x86 and LocalAppData equivalents, then
   a filtered recursive search). If missing, download `the old taskbar tool` - two URLs, each tried through
   Invoke-WebRequest, then `curl.exe`, then BITS - run it, and wait up to 180 s for the exe to appear.
2. Correct the `HKLM\...\Run` "the old taskbar tool" entry to the path that actually exists, ensure
   `HKCU\Software\the old taskbar tool\{Taskbar,Start,Windows}\Enabled = 1`, and start the process.
3. **Only if the old taskbar tool is running**, uninstall StartAllBack/StartIsBack via `QuietUninstallString`
   (falling back to `UninstallString` with `/silent` then `/S`), then delete its configuration:
   `HKCU\Software\StartIsBack`, `HKCU\Software\StartAllBack`, the HKLM equivalents, and the
   StartAllBack folders under Program Files, LocalAppData and AppData.
4. Clear the `StuckRects3` auto-hide bit and restart Explorer once.

**The gate matters.** The default-checked `removestartmenu` option unregisters
`StartMenuExperienceHost`, so removing StartAllBack before the CuteOS taskbar works would leave a
desktop with no taskbar and no Start menu. If the old taskbar tool is not running the script refuses to touch
StartAllBack and says so; `-Force` overrides, `-KeepStartAllBack` skips removal entirely.

A marker file (`shell-fixed.flag`) keeps the Explorer restart to the first run; later logons only
self-heal the the old taskbar tool install. `-Again` forces the full pass.

Unverified: `the old taskbar tool` has no documented silent switch I could check, so it is launched with no
arguments. If it needs a click, the script times out and logs that rather than claiming success.

Log: `%ProgramData%\PUPPYOS\shell.log`.

## Startup chain

`PUPPYOS-Startup.bat` is now NVIDIA profile -> xHCI IMOD -> `:affinity` -> `:shell` -> `:done`, with
every skip path falling through to the next step instead of jumping to the end.

## Documentation

- `Documentation\BIOS-Z790-14700KF.md` - a review of the supplied NVRAM dump with token numbers.
  Recommends four changes (DMI Gen3 ASPM L1 -> Disabled, Re-Size BAR -> Disabled to match the stated
  preference, Enhanced Multi-Core Performance -> Disabled, Bi-Directional PROCHOT -> Auto), explains
  why the C-state/Speed Shift block should stay as it is subject to a thermal check, and lists the
  anti-cheat constraints including the two `bcdedit` lines that are the first suspects if Valorant
  refuses to launch.
- `Documentation\Interrupt-Affinity.md` updated for the HT-off topology.

No registry values changed in this version. Not live-tested on Windows.
