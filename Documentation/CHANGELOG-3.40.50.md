# CuteOS 3.40.50

- Windows key and taskbar Start button work reliably, also in games: CuteShell's Windows-key hook now runs on its own thread and renews itself every 3 s, so Windows can't silently drop it (that caused the "Critical Error - sign out" box).
- The Start button cover hides behind fullscreen games and comes back the moment you alt-tab, and stays above the taskbar.
- CuteTool restarts CuteShell if it ever stops.
- Network extras (CuteOS-Network.ps1, runs once, backed up; undo with `CuteOS-Network.ps1 -Undo`): adapter power saving off for every NIC, connection-manager power management off, Energy Efficient Ethernet off where the driver names it `*EnergyEfficientEthernet`, name-resolution order (local, hosts, DNS, NetBIOS), full dynamic port range and 30 s TIME_WAIT. Restart once to finish.
