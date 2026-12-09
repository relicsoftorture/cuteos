# CuteOS 3.40.40

Catches the playbook up to CuteTool 3.40.40 (power plan fixes from 3.40.33-3.40.39 included) and adds the CuteOS look.

- **Cute cursors**: 17 original cursors - white with a pink-to-violet outline, a paw for links,
  animated busy/working spinners. Sharp at every Windows cursor size (32-128 px).
- **Cute sounds**: soft marimba/bell chimes for notifications, errors, device connect/disconnect,
  mail, reminders and UAC. Quiet on purpose (peak -16 dBFS). Everything else stays silent as before.
  Windows 11's startup chime can't be replaced without patching system files, so it isn't.
- **Violet accent** (#9B5CFF) instead of the old light blue. Change it any time in
  Settings > Personalization > Colors.
- **CuteOS theme** in Settings > Personalization > Themes: wallpaper + accent + cursors + sounds as one unit.
- **Cute dock** (new, written in Rust): a pastel launcher that drops down from the top edge of the
  screen - rest the mouse on the top edge (middle) or press Ctrl+Alt+Space. Apps are listed in
  `C:\ProgramData\PUPPYOS\dock.txt` (right-click the dock > Edit dock apps). It never appears over
  a fullscreen game and never touches other processes. On/off: CuteTool > Tools > Cute dock.
- **Rename finished**: system info (Settings > About), the boot menu entry, the power plan name and
  description, and the remaining tool windows now say CuteOS / CuteTool. Internal folder, task and
  file names stay PUPPYOS/PUPPYTOOL so updates keep working.
- Existing installs get all of this from the CuteTool update (applied once); CuteTool > Tools > Cute look reapplies it.
