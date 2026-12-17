# CuteOS 3.45.0

## New
- **Message Queuing (MSMQ) services off** (`cuteos\22-extra-privacy.yml`): `mqac`, `msmq`, `NetMsmqActivator`, `NetTcpActivator`, `NetPipeActivator`. MSMQ is not installed by default, so on most PCs nothing changes (errors are ignored).
- **No lock screen toasts** (`LockScreenToastEnabled = 0` under `PushNotifications`). The notification service is already off in CuteOS, so this only covers the case where you turn it back on.
- CuteTool 3.45.0: no more cut-off window growth on the Performance pages, those pages open without waiting, an elevated theme helper so admin windows (Registry Editor, admin Terminal) get the look, and a Discord input page (off by default). See the CuteTool release.

## Checked against a performance batch file and left out on purpose
- `EnableTransparency = 0`: CuteOS keeps it at 1 for the translucent taskbar and Start from CuteShell.
- `Win32PrioritySeparation = 0x18`: CuteOS already sets 42 (decimal), tuned for foreground responsiveness. Two different values would fight, so CuteOS's stays.
- The 14 `HKLM\SOFTWARE\Microsoft\DirectX` values (`D3D12_ENABLE_UNSAFE_COMMAND_BUFFER_REUSE`, `D3D11_MULTITHREADED`, ...): not documented by Microsoft and no source shows Windows reading them, so they are very likely no-ops. Not added.
- Per-app notification switches: redundant, because the notification service is off.
- Telemetry, GameBar, HAGS, dark mode, toast and Input Service values: already in CuteOS.
- The batch file wrote `...\PushNotification` (singular); the real key is `PushNotifications`, which is what CuteOS uses.

## Notes
- Nothing here touches a game process or anti-cheat; these are plain Windows service and policy settings.
