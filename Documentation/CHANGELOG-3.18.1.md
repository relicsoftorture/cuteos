# PUPPYOS 3.18.1

- Raw Accel: curve now applied at logon by scheduled task "PUPPYOS Raw Accel" (waits for the driver,
  logs to rawaccel-apply.log) instead of the Startup-folder shortcut, which didn't run.
- MSI Afterburner / HWiNFO: download.msi.com and hwinfo.com refused script downloads (403). Downloads
  now send browser headers; Afterburner also installs from a setup you downloaded into Downloads
  (Manual\Tuning\Install-Afterburner.bat); HWiNFO falls back to SourceForge.
- memtest_vulkan: asset matching fixed (exe/zip), asset names logged.
- Check PUPPYOS: shows the last Raw Accel logon result.
