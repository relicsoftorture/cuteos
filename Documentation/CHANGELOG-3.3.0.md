# PUPPYOS 3.3.0 - CuteOS shell by default, one owner for the whole shell

`Fix-Shell.ps1` rewritten with an explicit mode instead of being patched again:

| `-Shell` | Taskbar | Start / search |
|---|---|---|
| `CuteOS` (default) | CuteOS | CuteOS |
| `StartAllBack` | StartAllBack | StartAllBack |
| `Split` | StartAllBack | CuteOS |

CuteOS is the default because of what 3.2.1 ran into: an auto-hidden taskbar is revealed by whichever
program draws **both** the taskbar and Start. Split them and nothing reveals it on a Windows-key
press, because Explorer never learns Start opened. One owner and the Windows key behaves normally,
so `-AutoHide On` is usable again in CuteOS mode. It still defaults to `Off`, since that is verified
to work; turn it on once the CuteOS shell is confirmed good.

## What "fixing the CuteOS shell" actually means

The CuteOS taskbar, Start and search are drawn by **the old taskbar tool.exe**, not by Explorer. The
`HKCU\Software\the old taskbar tool\*` values are that program's settings and do nothing on their own. So the
script, before touching any switch:

1. finds `the old taskbar tool.exe` across Program Files, the x86 and LocalAppData equivalents, and a running
   process;
2. repairs the `HKLM\...\Run` entry to the path that actually exists - it has been found empty on
   this machine more than once;
3. starts it, and restarts it again after the Explorer restart, since killing Explorer can take it
   down with it.

If the exe is not found it says so plainly instead of setting a switch nothing will read.

Then `the old taskbar tool\{Taskbar,Start,Windows}\Enabled` are set for the chosen mode, and in CuteOS mode
`Taskbar\HideSeparator`, `Taskbar\Color` and `Start\PowerOpen` are restored to the values
`12-finalize.yml` writes.

## StartAllBack removal in CuteOS mode

StartAllBack injects a DLL into explorer.exe, so disabling its features does not get it out of the
way - it is uninstalled. Same safety gate as before: if the old taskbar tool is not running, the uninstall is
refused rather than leaving the machine with no taskbar and no Start menu at all. `-Force` overrides.

Changed from the earlier version: **the StartAllBack configuration is now kept**, not deleted, so
switching back later preserves the settings. `-PurgeConfig` removes it.

## Unchanged and still unverified

`WinkeyFunction` only matters in Split mode and its value mapping is still a guess. In CuteOS and
StartAllBack modes one program owns the key, so it does not come up.

Not live-tested on Windows.
