# PUPPYOS 3.21.0

- Backup: also exports the hidden BIOS settings (NVRAM) with SCEWIN (read-only).
- MSI Afterburner: firmer GPU fan curve for an older, not repasted card (30C 35% ... 78C 100%),
  written into Afterburner at install (Set-GPUFanCurve.ps1, backup of the old cfg).
- PUPPYTOOL Game mode: "Close apps" toggle - closes a configurable list (default Epic Games
  Launcher, Steam + their helpers) when a game starts; never a launcher the running game needs;
  Steam is shut down properly; optional reopen after the game. Settings dialog (games, apps).
- PUPPYTOOL "Match report" toggle (off by default): only when on, Intel PresentMon + nvidia-smi
  record the match; report (avg FPS, 1%/0.1% lows, stutters, GPU temp/power) saved to
  Documents\PUPPYOS Match Reports. PresentMon is downloaded (signed by Intel) on first enable.
