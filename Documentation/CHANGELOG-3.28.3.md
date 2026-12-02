# PUPPYOS 3.28.3

## Footstep EQ survives every restart
- **Why it wasn't working reliably:** PUPPYOS turns Windows sound "enhancements" off on every audio device at install. Equalizer APO runs as an enhancement, so wherever that switch was set, the footstep EQ was silently bypassed.
- **Install:** the "enhancements off" step now skips playback devices Equalizer APO is attached to. Recording devices and other playback devices stay off.
- **PUPPYTOOL 3.28.3:** new SYSTEM boot task "PUPPYOS Footstep EQ" (created when Equalizer APO is installed). At every boot it:
  - re-allows enhancements on the device(s) Equalizer APO is attached to
  - resets the EQ switch to off (PUPPYTOOL turns it on when a game starts)
  - restores missing presets or the config.txt include
- **PUPPYTOOL:**
  - resets the switch when it starts, so it can't stay on after a crash mid-game
  - warns when Equalizer APO isn't attached to any active playback device (new DAC, driver reinstall); HUD > Footstep EQ then re-opens the Configurator
- **Check PUPPYOS:** new "Footstep EQ" row.
