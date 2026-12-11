# PUPPYOS 3.9.3

- **Media player:** Island Media Controls removed - it draws into the Windows 11 XAML taskbar, which
  CuteOS's taskbar does not expose, so it never appeared. Replaced by **PUPPYOS Media Bar**: Taskbar
  Music Lounge 4.0.2 (Hashah2311) with two added settings, fully transparent background and centred
  on the taskbar. Windhawk compiles it on the PC; if that fails, stock Music Lounge is installed,
  centred by offset, with a glass background.
- **Network tweaks:** no longer wait for Get-NetAdapter (it returned nothing on this system, so the
  tweaks were deferred and never applied). Now gated on the NIC driver being installed (PnP +
  registry), and the RSS CPU is written as registry keywords (*RssBaseProcNumber etc.).
- **Check PUPPYOS** reads RSS from the registry and reports the new media player.
- **Unpin-USB-Test.bat** (Manual tools): removes the CPU 7 pin from the USB controller, to test
  whether it causes mouse dropouts.
- Known: the Hyyote service/driver block (20-tweaks) has never run - AME strips the double quotes in
  that inline command. Left as is for now, see the reply.
