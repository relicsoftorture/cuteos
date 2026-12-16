# CuteOS 3.42.0

## CuteTool: one window
- Every built-in tool is now a page inside CuteTool, with a sidebar of categories, a Back arrow, search (Ctrl+K) and smooth page transitions. Only tools that come from a GitHub download keep their own window.
- Display Manager and the Uninstaller are now native CuteTool pages (no PowerShell windows). The Display Manager opens again.
- Restyled Startup, CPU scheduler (P-cores and E-cores on separate rows, plain-language warnings), Interrupts and the other tools; dark dropdowns and number boxes everywhere.

## Appearance
- New Appearance pages: looks, wallpaper, folders, taskbar, context menu, sounds and cursors, applied through CuteShell and normal Windows settings.

## New tools
- Discord presence extras: away status, rotating lines, profiles, and a Discord conflict helper (Discord's own game detection, Riot connection).
- Window actions (keep on top, opacity, picture-in-picture), game library with play stats and a session recap, clip sorter, streamer privacy mode, desktop icon layouts, settings packs, first-run welcome and `PUPPYTOOL.exe --cmd` commands.
- Explorer reopens your folders after CuteShell restarts it.

## Safety
- Nothing touches a running game process. Window actions refuse games and fullscreen windows.

## Validation
- CI builds every page on Windows, walks all of them, and exercises the tools' logic; applying looks to a real monitor and some registry values still need a real CuteOS installation to verify.
