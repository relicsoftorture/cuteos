# PUPPYOS 3.22.0

- PUPPYTOOL HUD: Home / Tools tabs. Tools tab: BiosEditor, NvToolKit, NVIDIA Profile Inspector,
  NVIDIA profile re-import, NVCleanstall, CRU, HWiNFO, Afterburner, Raw Accel, Discord (Fixer),
  Discord optimizer, SCEWIN export, Auto sign-in. Each click checks the official source for an
  update, downloads it if newer (or not installed), then opens it (PUPPYTOOL-Tools.ps1, tools.log).
  Signatures checked where the author signs; new lxeoz versions open their VirusTotal report.
  Raw Accel (driver) is only announced, not auto-updated. Benchmark tools left out.
- Game mode: games are detected automatically (foreground program in a Steam/Epic/Riot/Xbox/GOG/EA/
  Ubisoft/...\Games folder, or fullscreen; launchers/browsers/players excluded) and tracked by
  process until that process exits - closed apps are reopened only then. Settings: "Add running
  game...", "Add .exe file...", "Add <last auto-detected game>". A game's own store launcher is never
  closed (Steam for Steam games, Epic for Epic games, ...).
