# PUPPYOS 3.24.0

- PUPPYTOOL: **Thread boost** (Process Lasso-style automatic optimizer, on by default, toggle in
  GAME MODE). While a game runs:
  - background apps in your session that use CPU (plus known ones: Discord, Spotify, Steam, Epic,
    Riot client, browsers, ...) move to the 12 E-cores (CPU sets), Below Normal CPU priority, Low
    I/O priority, and efficiency mode (EcoQoS) - EcoQoS only when the app has no visible window,
    so a Discord call or video you can see keeps full clock speed
  - the game gets High CPU priority through Windows' own IFEO setting (from the game's next
    start); PUPPYTOOL never opens the game process, so anti-cheat isn't involved. Existing
    priority settings are never overwritten.
  - alt-tab: the app you switch to, and all its helper processes (Discord/Chrome renderers,
    steamwebhelper, EpicWebHelper, WebView2), get normal settings back instantly through a focus
    hook - no stutter or tearing - and go back to the E-cores within 2 s after you leave them
  - never touched: Windows/system processes, audio, explorer/dwm, anti-cheat (EAC, Vanguard,
    BattlEye, FACEIT), overlays and recorders (Afterburner/RTSS, NVIDIA, OBS), Raw Accel, the
    game's own child processes
  - game closes / thread boost off / PUPPYTOOL exits: everything restored
  - log: C:\ProgramData\PUPPYOS\puppytool.log ("thread boost" lines)
- Check PUPPYOS: Thread boost row.
