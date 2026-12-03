# PUPPYOS 3.33.0

- PUPPYTOOL 3.33.0
  - **Sensors = TraySense, built in.** The taskbar sensors are now a port of TraySense 1.2 itself
    (github.com/DMTWEAKS/traysense, AGPL-3.0). They use its icons, its font (Segoe UI Variable), its
    one-row and two-row layout, and its hover graphs. Left-click opens Task Manager; right-click opens
    its full menu (readings, positions, show on other monitors, tray-icon mode, refresh rate, speed test).
    Text always stays white.
  - **SSD temperature** now reads the drive Windows is installed on, the same way TraySense does.
  - **CPU temperature and power** use TraySense's signed PawnIO modules (LGPL-2.1, SHA-256 checked),
    which ship with PUPPYTOOL now - nothing is downloaded.
  - **Battery reader removed** (the BatteryHub part). It could not read the Lamzu Inca, and no public
    protocol exists for it. Its leftovers (headsetcontrol.exe, battery-history.json) are deleted.
  - The media bar is unchanged.
