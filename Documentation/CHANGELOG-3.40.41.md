# CuteOS 3.40.41

The whole desktop now uses CuteTool's own look, and CuteShell arrives: CuteOS's own taskbar, Start menu
and Explorer customizer, written in Rust.

## CuteTool look everywhere
- **Colours from CuteTool itself**: accent #BEA9C7 (Theme.Accent) with its shades, #D3AECA as the
  secondary, dark mode, neutral graphite taskbar and title bars. Replaces the violet from 3.40.40, which
  was not actually CuteTool's colour.
- **Translucent taskbar and Start** are back on (`10-explorer.yml` had transparency off), and the
  Windows **Themes** service is on again, so the CuteOS theme can be picked in Settings > Personalization > Themes.
- **New cursors**: minimal and premium. White silhouettes with a thin graphite outline and a soft small
  shadow, readable on dark and light. No paws, gradients or decorations; only the busy spinners animate.
  Sharp at every cursor size.
- **Wallpaper**: an original abstract CuteOS wallpaper (3840x2160) - graphite with soft lavender/mauve
  light and the CuteTool four-point sparkle, dark on the left for desktop icons. Applied on new installs
  (existing desktops keep their current wallpaper). The three-character anime wallpaper is still to come.
- Sounds unchanged.

## CuteShell (new)
CuteTool > Tools > CuteShell. Engine: `cuteshell.exe`; settings: `%LOCALAPPDATA%\CuteOS\cuteshell.ini`.
- **Taskbar look**: Glass (CuteTool graphite, see-through, default), Clear (fully transparent), Tint (any
  colour at 20-75%), or Windows' own look; optional removal of the thin top line. Applied by a small
  module that Windows itself loads into Explorer through its XAML diagnostics API (the same mechanism
  TranslucentTB uses) - no files patched, no hooks, nothing in games. Re-applied automatically after
  sign-in and Explorer restarts.
- **Taskbar settings** with undo: alignment, app names (never combine), auto-hide, other monitors,
  search button, Task View.
- **CuteShell Start menu**: opens with the Windows key; pinned apps, every installed app (desktop and
  Store), type-to-search, power menu; CuteTool's colours and sparkle. The keyboard hook is removed
  whenever a fullscreen game runs. Windows' own Start and Search stay installed.
- **Explorer & right-click menu**: classic or Windows 11 menu, file extensions, hidden files, compact
  view, where Explorer opens, Gallery/Home in the sidebar.
- **Undo everything**: every value CuteShell changes is backed up first; "Undo everything" restores them
  and restarts Explorer.
- **Not offered** (would need Explorer patched on Windows 11, tested): taskbar icon size, icon spacing,
  taskbar on the top/sides.

## Playbook
- "Remove Windows Start Menu & Search" is now **off by default**.
- The dock and CuteShell now run as the normal user (CuteTool starts them through Explorer), so apps you
  open from them are no longer elevated. The dock's app list moved to `%LOCALAPPDATA%\CuteOS\dock.txt`
  (your old list is copied over).
- Check CuteOS reports cursors, accent, transparency, the Themes service and CuteShell.

Tested on Windows 11 24H2 (build 26100, the CI test machine). Windows 11 23H2 (22631) has not been
tested yet; `cuteshell.exe status` reports what your build supports.
