# PUPPYOS 3.9.6

- **Interrupt affinity removed completely** (use the old taskbar tool): Set-InterruptAffinity.ps1,
  Test-InterruptAffinity, the deferred re-run in Apply-Network, the NIC RSS CPU pin, the check rows,
  GoInterruptPolicy and Set-ProcessAffinity. Leftover scripts from older versions are deleted at install.
- **Windhawk removed. New PUPPYOS Media Bar**: a small own window (PowerShell + C# compiled by Windows'
  built-in .NET), centred on the taskbar, fully transparent (per-pixel alpha via UpdateLayeredWindow,
  not DWM - so CuteOS's transparency-off setting can't turn it white or black). Album art, previous /
  play-pause / next, title and artist; mouse wheel = volume. Hidden in fullscreen and when nothing
  plays. Starts at logon (all-users Startup, hidden). Log: media-bar.log.
