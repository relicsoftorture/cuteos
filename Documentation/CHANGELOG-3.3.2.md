# PUPPYOS 3.3.2 - auto-hide actually applies now

Setting auto-hide by writing `StuckRects3` and then restarting Explorer does not work, and that is
why 3.2.1 and 3.3.x appeared to do nothing. **Explorer keeps `StuckRects3` in memory and writes its
own cached copy back when it exits**, so the registry write was being overwritten by the very
restart meant to apply it.

It now goes through the documented API instead:

```
SHAppBarMessage(ABM_SETSTATE, lParam = ABS_AUTOHIDE|ABS_ALWAYSONTOP)   hide
SHAppBarMessage(ABM_SETSTATE, lParam = ABS_ALWAYSONTOP)                show
```

That takes effect immediately, needs no Explorer restart, and Explorer persists it itself.
`ABM_GETSTATE` is used to read the state back, so the log reports what the taskbar actually did
rather than what was requested. A registry fallback remains for the case where the API is
unavailable, but it now stops Explorer *before* writing and starts it after - the correct order.

Auto-hide is also re-applied after any Explorer restart later in the script, since a restart resets
the appbar state.

## Diagnostics for the CuteOS taskbar

Every value under `HKCU\Software\the old taskbar tool\Taskbar` is now logged. If the CuteOS taskbar is a window
drawn by the old taskbar tool.exe rather than a restyled Explorer taskbar, Explorer's auto-hide does not
govern it at all and the real setting will be one of those values. When the state read back does not
match what was asked for, the log says so explicitly instead of claiming success.

Not live-tested on Windows.
