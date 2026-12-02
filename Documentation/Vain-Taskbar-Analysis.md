# Why the Vain taskbar does not look right - analysis of Vain Playbook v2.0.0

## PUPPYOS is not the cause

Every file that touches the shell is **byte-identical** between stock Vain v2.0.0 and PUPPYOS:

```
10-explorer.yml        IDENTICAL      (taskbar, transparency, visual effects)
12-finalize.yml        IDENTICAL      (Vain Tools install + all VainTools\* keys)
05-services.yml        IDENTICAL      (themes service)
02-security.yml  07-scheduled-tasks.yml  09-privacy.yml  11-system.yml   IDENTICAL
```

PUPPYOS only differs in `01-setup.yml` (power plan, wallpaper), `03-apps.yml` (redists),
`06-performance.yml` (`Win32PrioritySeparation` 36 -> 37), `08-tweaks.yml`
(`SvcHostSplitThresholdInKB`), and its own `puppyos\*` files - none of which touch Explorer, DWM,
themes or Vain Tools.

So the taskbar behaves the same way on a stock VainOS install. This is how Vain ships, not something
PUPPYOS broke.

## The actual conflict

`12-finalize.yml` configures the Vain taskbar as semi-transparent:

```
HKCU\Software\VainTools\Taskbar  Color = 2147483648 = 0x80000000
                                 ARGB: alpha 0x80 (128/255) over black
```

But the same playbook also turns off everything that alpha needs:

| Setting | Where | Value |
|---|---|---|
| `EnableTransparency` | `vain/10-explorer.yml:452` | **0** |
| `themes` service startup | `vain/05-services.yml:17` | **4 (disabled)** |
| `TaskbarAnimations` | `vain/10-explorer.yml:444` | 0 |
| `VisualFXSetting` | `vain/10-explorer.yml:447` | 3 (Custom) |
| `ColorPrevalence` | `vain/10-explorer.yml:460` | 1 (accent on taskbar) |

A taskbar asking to be half-transparent black, on a system where transparency is disabled and the
Themes service - which owns visual styles - is disabled, has no path to render that way.

`VisualFXSetting = 3` is Custom and is not itself the problem; `EnableTransparency = 0` and the
disabled Themes service are.

**Fix:** `Fix-Shell.ps1 -VainVisuals On` sets `EnableTransparency = 1`, puts the `themes` service
back to Automatic and starts it, then restarts Explorer and Vain Tools. It costs a little DWM work -
which is the trade Vain deliberately made by turning them off.

## Second finding: the updater was being run wrong

Stock Vain installs Vain Tools as:

```
vain/12-finalize.yml:26   "%temp%\VainUpdater.exe" /silent
```

Earlier versions of `Fix-Shell.ps1` launched `VainUpdater.exe` with **no arguments**, which makes it
show its own window and wait for a click - so an unattended run would sit there until it timed out.
The `/silent` switch is now used, and the download has a second URL as a fallback.

## Context worth knowing

- `removestartmenu` is **checked by default in stock Vain too** (`playbook.conf` line 36-38), so
  `StartMenuExperienceHost` is removed on any Vain install. Vain's own Start is meant to replace it.
- `01-setup.yml` also kills `ShellExperienceHost` and disables `WpnService`.
- The `HKLM\...\Run` entry for Vain Tools is written at `12-finalize.yml:174`. On this machine it was
  found **empty** twice, which is why `Fix-Shell.ps1` repairs it on every run.

## What is still unknown

Whether the Vain taskbar's alpha genuinely depends on `EnableTransparency` is an inference from the
value being 0x80000000 and from both transparency paths being disabled. It is the only coherent
explanation visible in the playbook, but Vain Tools is closed source, so test it:
`-VainVisuals On`, then `-VainVisuals Off` to compare.
