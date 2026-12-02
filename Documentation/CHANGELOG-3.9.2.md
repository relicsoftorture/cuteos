# PUPPYOS 3.9.2

- **MSI message limits are now written.** The maximum for each device is read from Windows itself
  (DEVPKEY_PciDevice_InterruptMessageMaximum), so it no longer needs RWEverything's RwDrv.sys, which
  the Vulnerable Driver Blocklist was blocking. RWEverything is only a fallback now, and RwDrv is only
  loaded/unloaded if that fallback is actually used. The log shows "limit=N (hw max, from Windows)".
- Includes everything from 3.9.1.
- **Taskbar media player:** Taskbar Music Lounge replaced by **Island Media Controls 1.0.0**, set to
  the middle of the taskbar, fully transparent (Transparent borderless), hidden when nothing plays.
  Click it for previous / play-pause / next. Music Lounge and Fluent Media Player are removed.
