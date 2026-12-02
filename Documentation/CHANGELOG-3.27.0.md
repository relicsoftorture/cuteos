# PUPPYOS 3.27.0

## Match report: real input latency + settings diary
- Input latency (mouse/keys -> screen) and click latency (click -> screen), median and 90%,
  measured by PresentMon in every match report.
- Every report is stamped with the active settings (Thread boost + core 0, timer resolution,
  Raw Accel curve, monitor profile, footstep EQ) and saved to match-diary.csv. Each report ends with
  a ranking of the settings combinations you've played with (lowest input latency, then best 1% low).
- HUD > Match diary: the ranking across all games.

## Monitor profile (DDC/CI) - removed again in 3.28.2
- Learns your XG270's "desktop look" and "game look" (you set each once in the monitor menu,
  PUPPYTOOL reads what changed over the cable) and switches them when a game starts / ends.
- Suggested game look (clearest motion): PureXP Extreme (Ultra = clearest/darkest), brightness
  100, optional Black Stabilization 6. Desktop: PureXP off, response time Faster.
- Settings the monitor doesn't expose over DDC/CI stay as set in its menu - the wizard lists exactly
  what it can switch. Needs DDC/CI on in the monitor menu.

## Footstep EQ - HUD > Footstep EQ
- Installs Equalizer APO (open source) once, with a preset for Moondrop Lan: sub-bass -4 dB,
  +2 dB at 280 Hz, +3.5 dB at 2.2 kHz, Lan's 5 kHz peak -3 dB, -2 dB above 9 kHz, preamp -5 dB.
- On only while a game runs. One-time step: tick your output in Equalizer APO's Configurator, reboot.

## Driver modder - HUD > Driver modder
- Pick a Game Ready driver from NVIDIA's list; it downloads it from NVIDIA, verifies NVIDIA's
  signature, unpacks only Display.Driver + the installer core (7-Zip console, pinned hash), removes
  the EULA/consent prompts and installs it clean. Optional: keep Control Panel / HD Audio / PhysX.
- Afterwards: Control Panel app removed and its container service disabled (barebone), telemetry
  opt-out, PUPPYOS NVIDIA profile + P-states re-applied, GPU interrupt pin checked, Afterburner back.
- Driver files are never modified (signatures intact, no test signing). Packages are kept in
  C:\ProgramData\PUPPYOS\Drivers for rollback. Log: driver-modder.log
