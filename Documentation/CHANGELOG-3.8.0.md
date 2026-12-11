# PUPPYOS 3.8.0

## Network: your 0._Network.bat
- Shipped as `PUPPYOS-Network.bat`, run by `Apply-Network.ps1` only once a wired adapter has a
  working driver and a link; otherwise deferred to the next logon (HKLM RunOnce). Runs after CuteOS's
  network step, so its values win. Windows Update cannot swap the NIC driver afterwards (CuteOS:
  ExcludeWUDriversInQualityUpdate=1, SearchOrderConfig=0).
- Fixed in the .bat: `pause` (would hang the install), `**UsoIPv4` typo, `TCPUDPChecksumOffloadIPv4`
  missing its `*`, NetbiosOptions path (`Services\Services`) and type, TcpAckFrequency /
  TcpDelAckTicks / TCPNoDelay written to the parent key instead of each interface.
- RSS processor set to CPU 6, the NIC's interrupt CPU (the .bat turns RSS on).
- `30-network-bbr2.yml` removed (the .bat sets BBR2 on more templates), and the installer's
  low-latency Ethernet checkbox removed (the .bat already does it, on any build).

## Interrupt affinity
- Mouse/keyboard controller -> CPU 7, NIC -> CPU 6. MSI on with hardware-max message limits and
  priority High on every device, unchanged.

## Manual
- Only `CRU\` and `SCEWIN 5.05.01.0002\` (extracted from your archive - a RAR named .zip - all six
  files CRC-verified). nvram.txt, BIOS-*.bat, Get-SCEWIN.ps1 and README removed.

## Structure
- PUPPYOS tasks merged into: 00-start, 10-apps-and-tools, 20-tweaks (extra, nvrx, Hyyote guide,
  Opline - in that order), 30-network, 40-startup, 99-finish.
- Removed from the playbook: PUPPYOS-Rescue (would undo the Opline NVIDIA choice),
  PUPPYOS-Revert-Opline (re-applies the old files- Hyyote values incl. Services\Null Start=4),
  PUPPYOS-Revert-Hyyote.
- NVIDIA profile: imported once at install only (already the case since 3.6.5).
