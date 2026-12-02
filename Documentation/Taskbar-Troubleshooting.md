# Taskbar does not appear / Windows key does nothing / Vain taskbar dead

Run `Executables\Repair-Taskbar.ps1` elevated. It reports and changes nothing unless you pass a
`-Fix` switch. Report goes to the console and `%ProgramData%\PUPPYOS\taskbar.log`.

```
powershell -NoProfile -ExecutionPolicy Bypass -File "%ProgramData%\PUPPYOS\Repair-Taskbar.ps1"
```

## The three causes this playbook can create

### 1. The Start menu package is removed (most likely cause of "Windows key does nothing")

`playbook.conf` has a feature page "Start Menu Configuration" whose single option, **"Remove Windows
Start Menu & Search"** (`removestartmenu`), is **checked by default**. It runs:

```
Configuration/vain/04-debloat.yml:195   !appx  Microsoft.Windows.StartMenuExperienceHost*  (family)
Configuration/vain/04-debloat.yml:196-197  *CortanaUI*, *CortanaUIFullTrustApp*
Configuration/vain/04-debloat.yml:341   *Global.StartMenu*
```

With `StartMenuExperienceHost` unregistered, pressing the Windows key has no Start menu to open. That
also removes the reveal that opening Start would have given an auto-hidden taskbar, which is why the
two symptoms arrive together.

Fix, in order of preference:

- `-RestoreStartMenu` re-registers the package if the files are still in
  `C:\Windows\SystemApps\Microsoft.Windows.StartMenuExperienceHost_cw5n1h2txyewy`
  (`Add-AppxPackage -Register ... -DisableDevelopmentMode`). Sign out and back in afterwards.
- If the files are gone, re-registering cannot work. That needs an in-place repair install
  (`setup.exe /auto upgrade` from a Windows ISO) or a reinstall with that option **unchecked**.

### 2. The Vain taskbar is not an Explorer setting (most likely cause of "Vain taskbar does not work at all")

`Configuration/vain/12-finalize.yml` writes:

```
HKCU\Software\VainTools\Taskbar  Enabled=1, HideSeparator=1, Color=2147483648
HKCU\Software\VainTools\Start    Enabled=1, PowerOpen=1
HKLM\...\CurrentVersion\Run      "Vain Tools" = "C:\Program Files\vain\Vain Tools.exe"
```

Those are **settings for a separate program**, `Vain Tools.exe`. It is installed by `VainUpdater.exe`,
which line 25 of the same file downloads from
`https://raw.githubusercontent.com/flashhez/VainTools/main/VainUpdater.exe` at apply time.

So if that download or install failed - no internet at that moment, GitHub blocked, the updater
erroring out - the registry says the Vain taskbar is enabled while nothing exists to draw it. The
autostart entry then points at a file that is not there, silently.

The script reports whether `C:\Program Files\vain\Vain Tools.exe` exists and whether it is running.
If it is missing, re-run the Vain updater or the Vain Toolbox installer. If it exists but is not
running, start it by hand and see whether the taskbar appears.

The same applies to Vain Governor: the per-game `HKCU\Software\VainGovernor\...` rules in
`12-finalize.yml` do nothing without Vain Tools installed.

### 3. StartAllBack is still hooked into Explorer

StartAllBack (and StartIsBack) replace the taskbar by loading a DLL **inside explorer.exe**. Turning
its features off in its own settings does not unload that DLL, so the taskbar can sit in a
half-replaced state where it never reveals itself - which matches "stays hidden unless I go to a
fullscreen app or desktop".

To rule it out: **uninstall it fully** (Settings > Apps), reboot, test. Disabling is not enough.

StartAllBack is not installed by this playbook, so it came from somewhere else on the machine.

## Secondary contributors the playbook creates

| What | Where | Effect | Switch |
|---|---|---|---|
| `themes` service disabled | `vain/05-services.yml:17` | visual styles and shell appearance | `-ReenableThemes` |
| `WpnService` disabled | `vain/01-setup.yml:85-86` | notification area | `-ReenableWpn` |
| `ShellExperienceHost` killed | `vain/01-setup.yml:95` | shell surfaces; respawns | - |
| Taskbar auto-hide bit | `StuckRects3\Settings[8]` | `0x03` = auto-hide on | `-ClearAutoHide` |

The playbook does **not** set auto-hide itself, so if byte 8 is `0x03` it came from StartAllBack, Vain
Tools, or a manual change.

## Suggested order

1. Run the script with no switches and read the report.
2. Uninstall StartAllBack completely. Reboot.
3. `-ClearAutoHide -RestartExplorer` if the report shows auto-hide on.
4. `-RestoreStartMenu` if the package is unregistered but the files are present. Sign out and in.
5. Reinstall Vain Tools if `Vain Tools.exe` is missing and you want the Vain taskbar.
6. `-ReenableThemes` if the taskbar still looks or behaves wrong.

Not tested on Windows.
