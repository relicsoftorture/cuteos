# PUPPYOS 3.0.0 - RWEverything is bundled, IMOD runs from the Startup folder

## No more manual RWEverything install

RWEverything now ships inside the playbook at `Executables\rwe` and is copied to `C:\Windows\rwe`
during apply, which is the path `imod.ps1` already expects. The download is gone entirely - the
official host answers that URL with an HTML page (`3C 21 64 6F` = `<!do`, a different hash every
attempt), so it was never going to work, and a hash pin against a moving HTML page was meaningless.

`Rw.exe` carries `RwDrv.sys` compiled into itself (`d:\src\rw\rwxe3\rw\driver\objfre_win7_amd64\amd64\RwDrv.pdb`
is in the binary) and drops it at runtime, so there is no separate driver file to ship or verify.

Bundled: `Rw.exe`, `Rw.ini`, the ten `.IRW` register-definition files, and `imod.ps1`. Left out:
`rw.chm` (help only) and the stale `RwDebug.rw` / `Log.txt` from the source machine.

## IMOD moved to the Startup folder

`Executables\PUPPYOS-IMOD.bat` is copied to `%ProgramData%\PUPPYOS` and a shortcut to it goes in the
Startup folder, matching the extra layout.

**The All Users Startup folder**, not the per-user one:
`%ProgramData%\Microsoft\Windows\Start Menu\Programs\StartUp`. This matters. AME applies the playbook
as `WORKGROUP\CUTEOS$` - LocalSystem - so `%USERPROFILE%` at apply time is
`C:\Windows\system32\config\systemprofile`. A shortcut dropped into "the Startup folder" the obvious
way lands in SYSTEM's profile and never runs for the actual user. The common folder runs for whoever
logs in.

The shortcut is minimised (`WindowStyle = 7`) so no console flashes at logon.

The wrapper also:
- self-elevates if it is not already elevated. UAC is off in this playbook so an administrator
  already has a full token and that branch never fires, but it keeps working if UAC is turned back on;
- stops and deletes the `RwDrv` service afterwards. Leaving the kernel driver loaded is the anti-cheat
  exposure, not the register write, so it does not stay resident.

## `\PUPPYOS\Boot` removed

IMOD was the only thing left in it, so the boot task and `PUPPYOS-Boot.bat` are deleted. What runs
when is now:

| What | When | As |
|---|---|---|
| xHCI IMOD | every logon, Startup folder shortcut | the logged-in user, elevated |
| NVIDIA profile, CuteOS shell, TraySense | every logon, `\PUPPYOS\Logon` | BUILTIN\Users, highest available |
| Interrupt affinity | once, at install, then the task is deleted | LocalSystem |

IMOD repeats because it is a volatile MMIO register that resets on every power cycle. The affinity
values are registry state that survives reboots, so they are applied once.

`PUPPYOS-Startup.bat` is gone, replaced by `PUPPYOS-IMOD.bat` and `PUPPYOS-Logon.bat`.

## PUPPYOS-Repair.ps1

Installs RWEverything from the bundled folder instead of downloading, builds `imod.ps1` from
`XHCI-IMOD-Interval.ps1` with the right `$rwePath` if it is missing, creates the Startup shortcut,
deletes the obsolete `\PUPPYOS\Startup` and `\PUPPYOS\Boot` tasks, and runs IMOD immediately.
`-RwSource <folder>` points it at RWEverything somewhere else. The `-RwZip` and `-RwSha256` options
are gone with the download.

Not live-tested on Windows.
