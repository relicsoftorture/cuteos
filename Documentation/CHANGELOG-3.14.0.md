# PUPPYOS 3.14.0

- NVIDIA: dynamic P-states off at every logon (PUPPYOS-GPU.ps1, re-applied after clean driver installs).
  CUDA - Force P2 State was already Off in the PUPPYOS NVIDIA profile; Manual\NVCleanstall now has
  Import-NVIDIA-Profile.bat to re-import it after a clean driver install.
- .NET Framework 3.5 and reserved storage off at the very start (before Windows Update is blocked).
- Component store cleanup (/ResetBase) at the very end.
- Sound enhancements off on every playback/recording device.
- Flow Launcher 2.1.4 (SHA-256 pinned).
- Spotify + SpotX (new theme, podcasts/ad sections off, updates blocked, no autostart) + Spotify prefs:
  hardware acceleration off, friend activity off.
- Check PUPPYOS: rows for Flow Launcher, Spotify, .NET 3.5, NVIDIA P-states.
