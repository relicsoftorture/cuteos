# PUPPYOS 3.2.0 - split shell: StartAllBack taskbar, Vain search

3.1.x switched the whole shell over to StartAllBack, which also took the Start menu and search.
`Fix-Shell.ps1` now splits them:

| Part | Owner |
|---|---|
| Taskbar | StartAllBack |
| Start menu / search | Vain (default), or StartAllBack with `-StartMenu StartAllBack` |

## What changed

- `HKCU\Software\VainTools\Taskbar\Enabled = 0` - StartAllBack draws the taskbar.
- `HKCU\Software\VainTools\Start\Enabled = 1` - Vain draws Start and search again. 3.1.0 set this
  to 0, which is what took the Vain search away.
- `Start\PowerOpen = 1` restored alongside it, matching `12-finalize.yml`.

## Regression fixed: Vain Tools was no longer being kept alive

When `Fix-VainShell.ps1` was replaced by `Fix-Shell.ps1`, the logic that located Vain Tools.exe,
corrected the `HKLM\...\Run` entry and started the process went with it. Vain's Start and search are
drawn by that process, not by Explorer, so the registry switch alone does nothing - the Vain search
could not have come back without it. That logic is restored and runs before anything else.

If `Vain Tools.exe` cannot be found, the script says so plainly rather than silently leaving a dead
switch set.

## WinkeyFunction - best guess, flagged

For the Vain search to receive the Windows key, StartAllBack has to stop claiming it.
`WinkeyFunction` is the relevant value and is set to 1 when Vain owns Start, 0 when StartAllBack
does.

**This one is unverified.** StartAllBack's value mapping is not documented anywhere this build
environment can reach, so 1 is a best guess at "not StartAllBack's menu". If the Windows key still
opens the StartAllBack menu, set the Windows-key behaviour in the StartAllBack UI, export
`HKCU\Software\StartIsBack`, and the correct value will be in the diff.

Everything else from 3.1.1 is unchanged: taskbar style default, taskbar clear, MSI limits probed
from PCI config space.

Not live-tested on Windows.
