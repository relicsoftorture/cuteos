# PUPPYOS 3.9.1

Fixes for what did not apply in 3.9.0.

- **NIC driver**: your Realtek 2.5GbE driver (rt25cx21x64, 1125.031.50.0603, WHQL-signed by Microsoft)
  is bundled and installed (Install-NicDriver.ps1, before CuteOS's network step). Files are SHA-256
  checked first; if Windows keeps another driver, it is forced on. Log: nic-driver.log.
  CuteOS blocks Windows Update driver installs, so the driver Setup put on the NIC was never replaced.
- **Wallpaper**: AME stripped the quotes around "user32.dll", so the inline C# never compiled. Moved to
  Set-Wallpaper.ps1, plus the Wallpaper registry value is now set directly. Log: wallpaper.log.
- **Manual folder**: was never copied to the PC. It now ships inside Executables and is copied to
  Desktop\PUPPYOS Manual (CRU guide + SCEWIN).
- **Network tweaks**: the link came back 5 s after the 2-minute wait ended, so they were deferred.
  Wait is now 5 minutes, and the media-type filter is dropped.
- **Windhawk**: Taskbar Fluent Media Player (was already on the PC, not added by PUPPYOS) is switched
  off so only Music Lounge shows.
- **Check PUPPYOS.bat** on the desktop: read-only, plain-language list of what applied.

Not changed: USB IMOD still needs RwDrv.sys, which Windows' Vulnerable Driver Blocklist (and
Vanguard) block. UAC is already off (EnableLUA=0); that was not the cause.
