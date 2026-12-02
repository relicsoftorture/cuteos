# PUPPYOS 3.20.0

- PUPPYTOOL native: PUPPYTOOL.exe built on the PC by Windows' own .NET compiler (csc) at install -
  starts instantly, dark-violet HUD (left-click the tray icon) + quick menu (right-click). Falls
  back to the PowerShell tray version if the build fails (puppytool.log).
- Startup cleaner (task "PUPPYTOOL Clean", 90 s after sign-in, Windows background priority, stops
  if a game starts): temp, Windows Update / Delivery Optimization cache, crash dumps, error
  reports, old CBS/DISM logs, Discord/Steam/Spotify/browser caches (closed apps only, no cookies or
  songs), Fortnite/Valorant logs. Shader caches only after an NVIDIA driver change. Never Prefetch,
  thumbnail/font caches, Recycle Bin. Also "Clean now" in PUPPYTOOL.
- Media bar: docked into the taskbar (child of Shell_TrayWnd) - shown/hidden by Windows with the
  taskbar, no alt-tab delay; floating fallback now hides inside the focus hook.
- Check PUPPYOS: native PUPPYTOOL, startup cleaner result.
