# PUPPYOS 3.30.0 (PUPPYTOOL 3.30.0)

## New HUD
- Four tabs: **Home**, **Config**, **Tools** and **RPC**. On/off settings now use switches.
- Everything that tunes the PC is now in **Config**:
  - CRU and Restart64
  - NVIDIA profile, Profile Inspector, NvToolKit, NVCleanstall, Driver modder, Afterburner
  - BiosEditor and SCEWIN
  - Raw Accel, Mouse tuner, Footstep EQ setup and Timer test
- **Tools** has apps, backups, match diary, settings and GitHub updates.
- The paw is drawn at high resolution: tray icon, HUD logo and status card.

## Discord Rich Presence (RPC tab)
- Turn it on from the switch. **Customize** sets what it shows:
  - two lines for the desktop and two for in-game (or nothing in-game)
  - big and small pictures with hover text
  - activity type and timer
  - up to 2 buttons
- Placeholders: `{game}`, `{plan}`, `{version}`, `{lastfps}`.
- Spotify: `<spotify>` shows "song - artists". `<song>` and `<artist>` are also available.
  - **Log in to Spotify** in Customize to read it from your Spotify account.
  - Without a login, it's read from the Spotify app's window.
  - A line that uses them is left out while nothing plays.
- **Save paw image** writes a 1024 px PNG to your desktop for your Discord app's art assets.
- The preview shows roughly what Discord displays.

## Fixes
- CuteOS apps were never recognised by their install folder: the check had a stray control character.
- PUPPYTRINITY is now updated before the PUPPYTOOL installer restarts PUPPYTOOL.
- Games from your list now get their process ID, so Thread boost leaves their helper processes alone.
