# 3.48.0

**Not measured on a gaming PC yet.** The code is tested on Windows build machines; what it does to your frame times has to be measured on your PC (Tune > Compare).

## ThreadBoost 2.0
- **Fixed:** the part that guides single game threads never worked. Windows refused every call (fields in the wrong place: error 87; wrong permission: error 5). It now works, reads back every change, and puts back the core Windows had chosen.
- **Adaptive** is the new default: it leaves threads alone unless the main or render thread sits on an E-core, on a core that is busy with driver work, or both share one core. If frame times get worse for a minute, it stops for that game.
- **Games with an anti-cheat** (Fortnite, Valorant, Roblox): single threads are not guided unless you turn it on (Tune > ThreadBoost). Background programs still move to the E-cores.
- Core 0 is no longer reserved for new installs. An existing reservation stays until you turn it off.
- Far less work of its own: one Windows call instead of about 100 performance counters.

## Driver manager
- Minimal, Gaming and Custom. Everything a part needs is read from NVIDIA's own package and shown before the install.
- **Fixed:** the Control Panel box asked for a package name that no longer exists.
- Checks this exact card and Windows build, and that the INF and every kernel file are in the signed catalog.
- Keeps the current driver as its signed package. It goes back by itself if the card does not work, or later with one button, without internet.

## Network
- Only settings and values the driver really offers are written. (The Realtek 1125.31 driver has no RSS; the RSS values CuteOS wrote were never read and are removed.)
- If the connection does not come back after a change, the old values return by themselves, also after a crash.
- The network test compares in random pairs and keeps a value only if the difference is clear. Never during a game or a remote session.
- Undo now also restores the TCP settings.

## New pages
Tune: ThreadBoost, Compare, Optimizations. Devices: GPU tuning, Driver manager, Network tuning, Device map. *Optimizations* lists 49 settings with what is known about them, what they are now, conflicts, and a way back.

## Retired
- The two HDCP values: they weaken content protection and the current NVIDIA driver does not contain them. CuteOS removes its own copies.
- Everything else stays as it was. Values with no proven effect are marked in *Optimizations*; you decide.
