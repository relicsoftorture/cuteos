# PUPPYOS 3.10.0

- **IMOD works again:** Microsoft's vulnerable driver blocklist is turned off
  (HKLM\SYSTEM\CurrentControlSet\Control\CI\Config  VulnerableDriverBlocklistEnable = 0), because it
  revokes RWEverything's RwDrv.sys (Code Integrity 3023/3077). Effective after the reboot.
  Security cost: every driver on Microsoft's revoked list can load. Undo: set it to 1, reboot.
- imod.ps1 prints a clear "RwDrv.sys did not load" message instead of crashing on Substring.
- Includes the PUPPYOS Media Bar (transparent, centred, outlined text, no album art).
