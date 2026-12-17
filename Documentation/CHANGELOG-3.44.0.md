# CuteOS 3.44.0

## New
- **Extra privacy and quiet settings** (`cuteos\22-extra-privacy.yml`): generative AI and AI data analysis policies off (24H2 and newer only), application compatibility tracing off, malware-removal-tool infection reports off, phone app Resume off, Ink Workspace suggestions off, Office add-in telemetry blocked, no thumbnails or thumbs.db on network folders, no wait for idle at sign-in, apps are not reopened after a restart, no first-sign-in animation, no lock-screen slideshow or widgets, Dynamic Lighting off, no Windows Backup reminders, Automatic Maintenance never wakes the PC, `ProgramDataUpdater` task off, `whesvc` off, IPv4 preferred over IPv6 (IPv6 stays on).
- Four more right-click entries blocked (Share, Give access to, Include in library, Ask Copilot). They are blocked, not deleted.
- More leftover Store apps removed: Journal, News, old Bing apps (Finance, Sports, Travel, Food and Drink, Health and Fitness, Translator), Print 3D, Sway, OneConnect, PC Manager, Prime Video, TikTok, Instagram, Facebook, LinkedIn, Adobe Express, King games.
- **Service backup and offline restore.** Before anything is changed the playbook saves every service's original start type to `C:\ProgramData\PUPPYOS\Backup\Original\`. `services.reg` undoes it from a running Windows. If Windows no longer boots, run `Restore-Offline.cmd` from the recovery command prompt (steps in `README.txt` next to it). The backup is written once and never overwritten.
- **Before/after numbers**: `Measure-CuteOS.ps1 -Label before`, `-Label after`, `-Compare before,after` (used RAM, processes, running services, startup entries, last boot time). The playbook saves a `before-cuteos` snapshot at the start.
- CuteTool 3.44.0: new Windows tweaks list with status, undo and history, plus the dashboard changes (see the CuteTool release).

## Logging off
- **Disable-Logging.ps1** is the last playbook step. It switches off every Windows event channel that is on (Defender's channels are left alone), every ETW autologger (not only the ones listed before), and every audit policy category, then clears the logs. The Event Log service itself stays on: it is protected, many services depend on it, and with the channels off it has nothing to write.
- **Restore-Logging.ps1** turns it all back on from the state saved at the first 3.44.0 run (`Backup\Original\eventlog-channels-enabled.txt`, `autologgers.reg`, `auditpol.csv`). Steps are in `README.txt` in the backup folder. Log of what was switched: `C:\ProgramData\PUPPYOS\disable-logging.log`.
- **NVIDIA:** telemetry opt-outs, driver error/warning logging and the NVIDIA tasks were already off. Added: the `NvTelemetryContainer` service (older driver packages only). The NVIDIA container writes small log files of its own that have no off switch.
- **Realtek:** the bundled 2.5GbE driver has no logging setting. It can only write to ETW and the System event log, which the steps above switch off. The Realtek audio service is left alone (Realtek Audio Console and jack detection need it).
- Also off: `dmwappushservice`, `InventorySvc` (newer builds).
- Cannot be turned off: CBS and DISM logs under `C:\Windows\Logs`, setup logs, and files that other programs write themselves.
- Crash dumps and the crash event were already off in 3.43. Without logs and dumps, a boot crash is much harder to diagnose: run Restore-Logging.ps1 first.

## Changed
- NTFS compression is back to the Windows default (`fsutil behavior set disablecompression 0`). With it off, servicing can fail and roll back cumulative updates.

## Not added on purpose
- Windows Update restart policy (updates are already disabled by the playbook), network adapter power values (not verified for the Realtek driver), Xbox services, Mail/Calendar/People sync services, the network connectivity probe.
- Optional items that can break apps (app privacy force-deny, Clipboard history service, IP Helper service, tray auto-hide) are in CuteTool's tweak list, off by default.

## Notes
- Every registry value from `22-extra-privacy.yml` is also in CuteTool > Windows tweaks, which shows whether it is still in place and can turn it off again.
- Nothing here touches a game process or anti-cheat; these are plain Windows policy and service settings.
