# PUPPYOS 3.3.1 - auto-hide default changed to Keep

`Fix-Shell.ps1 -AutoHide` now defaults to `Keep` instead of `Off`.

`Fix-Shell.ps1` runs from the `\PUPPYOS\Logon` task at every logon with no arguments. With the
default at `Off`, every sign-in would silently force the taskbar back to permanently visible and
overwrite whatever the user had set. Auto-hide now only changes when it is explicitly asked for:

```
Fix-Shell.ps1 -AutoHide On    # hidden until revealed
Fix-Shell.ps1 -AutoHide Off   # permanently visible
```

The current state is still logged on every run either way, read from `StuckRects3\Settings[8]` bit 0.

Not live-tested on Windows.
