# PUPPYOS 3.32.0

## Your tweak checklist
- The 306 settings ticked in the "PUPPYOS tweak checklist" are applied
  (`Configuration\puppyos\25-checklist.yml` + `Executables\Apply-Checklist.ps1`):
  - 19 preinstalled apps removed, 52 services and 86 scheduled tasks disabled.
  - Privacy / telemetry / Copilot / Recall policies, Game Bar protocol handlers, input and
    typing personalization off, Windows Error Reporting off, VBS policy off.
  - USB / PCI D3cold and USB link power management off, NIC power saving keywords off.
  - netsh TCP/IP globals, HDCP 2.2 off in the NVIDIA driver key, boot logo off.
  - NVIDIA profile: Ambient Occlusion, MFAA, Whisper Mode, background FPS cap and frame-rate limiter off,
    Platform Boost on (added to `PUPPYOS-Base.nip`; `v2.nip` is untouched).
- Already installed? PUPPYTOOL 3.32.0 applies the same changes once (`PUPPYOS-Update-3.32.ps1`,
  log `os-update.log`), 2 minutes after it starts and never during a game. Reboot once afterwards.

## Kernel (documented values only)
- `ThreadDpcEnable` back to the Windows default (on). Microsoft: with it at 0 threaded DPCs
  "execute as ordinary DPCs" (DISPATCH_LEVEL) - more DPC time, the opposite of the goal.
- `PowerThrottlingOff` removed: an unofficial switch that fights EcoQoS, which Thread boost now uses to keep
  background apps on the E-cores. The foreground game is never throttled.
- Everything else (`SerializeTimerExpiration`, `TimerCheckFlags`, `CacheAwareScheduling`,
  `MaximumSharedReadyQueueSize`, `GraphicsDrivers\Scheduler`) is undocumented - kept as is; measure with
  PUPPYTOOL > Latency check before changing any of them.

## Taskbar
- The standalone media bar and TraySense are retired: PUPPYTOOL 3.32.0 has them built in (Tray customization),
  plus BatteryHub's device batteries. PawnIO stays installed for the CPU temperature.

## PUPPYTOOL 3.32.0
- Tray customization: media bar, sensors (TraySense), batteries (BatteryHub), microphone mute.
- Thread boost v3: smart CPU reserving, E-core optimizer for Windows' batch workers, DWM rule, ETW trimming.
