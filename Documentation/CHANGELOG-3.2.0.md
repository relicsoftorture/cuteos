# PUPPYOS 3.2.0 - split shell: StartAllBack taskbar, CuteOS search

3.1.x switched the whole shell over to StartAllBack, which also took the Start menu and search.
`Fix-Shell.ps1` now splits them:

| Part | Owner |
|---|---|
| Taskbar | StartAllBack |
| Start menu / search | CuteOS (default), or StartAllBack with `-StartMenu StartAllBack` |

## What changed

- `HKCU\Software\the old taskbar tool\Taskbar\Enabled = 0` - StartAllBack draws the taskbar.
- `HKCU\Software\the old taskbar tool\Start\Enabled = 1` - CuteOS draws Start and search again. 3.1.0 set this
  to 0, which is what took the CuteOS search away.
- `Start\PowerOpen = 1` restored alongside it, matching `12-finalize.yml`.

## Regression fixed: the old taskbar tool was no longer being kept alive

When `the old taskbar tool.ps1` was replaced by `Fix-Shell.ps1`, the logic that located the old taskbar tool.exe,
corrected the `HKLM\...\Run` entry and started the process went with it. CuteOS's Start and search are
drawn by that process, not by Explorer, so the registry switch alone does nothing - the CuteOS search
could not have come back without it. That logic is restored and runs before anything else.

If `the old taskbar tool.exe` cannot be found, the script says so plainly rather than silently leaving a dead
switch set.

## WinkeyFunction - best guess, flagged

For the CuteOS search to receive the Windows key, StartAllBack has to stop claiming it.
`WinkeyFunction` is the relevant value and is set to 1 when CuteOS owns Start, 0 when StartAllBack
does.

**This one is unverified.** StartAllBack's value mapping is not documented anywhere this build
environment can reach, so 1 is a best guess at "not StartAllBack's menu". If the Windows key still
opens the StartAllBack menu, set the Windows-key behaviour in the StartAllBack UI, export
`HKCU\Software\StartIsBack`, and the correct value will be in the diff.

Everything else from 3.1.1 is unchanged: taskbar style default, taskbar clear, MSI limits probed
from PCI config space.

Not live-tested on Windows.
