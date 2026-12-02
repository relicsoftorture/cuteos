# PUPPYOS 3.24.2

- PUPPYTOOL was never installed (since 3.22): Install-PUPPYTOOL's "stop the running PUPPYTOOL.ps1"
  step matched its own name (Install-PUPPYTOOL.ps1) and killed itself right after starting. That
  also skipped the CRU fastscan profile, the PUPPYOS Desktop power plan and the startup cleaner,
  which it installs. Fixed (matches only ...\PUPPYTOOL.ps1, never its own process).
- Media bar didn't start: its window code failed to compile (a method named Dock() clashed with
  Windows Forms' Dock property). Renamed.
- (3.24.1) Discord install no longer kills the installer/updater mid-way.
