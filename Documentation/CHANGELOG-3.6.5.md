# PUPPYOS 3.6.5

## Removed
- `PUPPYOS-Repair.ps1` and the `\PUPPYOS\Logon` task it created (which imported the NVIDIA profile
  and ran the shell and TraySense fixers at every logon)
- `Fix-Shell.ps1`, `Repair-Taskbar.ps1`, the StartAllBack copy
- `Fix-TraySense.ps1` (only ever run from the removed logon task), `Install-Apps.ps1` and
  `DevManView.exe` (never used)

No scheduled tasks remain. Leftover `\PUPPYOS\*` tasks and the removed scripts are deleted when
installing on top of an older PUPPYOS.

## What still runs
At every logon, from the all-users Startup folder (UAC is off, so no prompts):
- `PUPPYOS-IMOD.bat` - xHCI interrupt moderation off
- `TraySense.exe`

Once at install, from the new `PUPPYOS-Install-Startup.ps1`: the NVIDIA profile import (60 s cap,
so an error dialog can no longer hang the install), and the interrupt affinity.

## Set-InterruptAffinity fixes
- Backup file: Windows PowerShell 5.1 returns a JSON array from ConvertFrom-Json as one object, so
  the backup got nested (`affinity.log`: "1 device(s) recorded", then "15"), which would also have
  broken `-Revert`. Now flattened and de-duplicated, keeping the oldest entry per device.
- Fixed slots: mouse/keyboard controller(s) -> CPU 2, NIC -> CPU 3. Before, each device took the next
  CPU in turn, so a second controller would have pushed the NIC to CPU 4.
- Mouse/keyboard detection no longer counts every "HID-compliant" device (headset buttons, RGB).
- Runs with `-Again` at install, so a marker left by an earlier install can't make it skip.

## New: Test-InterruptAffinity
Shows what is configured in the registry, then measures hardware interrupts per CPU while idle,
while moving the mouse, and during a download, and says WORKING / NOT IN EFFECT per device.
