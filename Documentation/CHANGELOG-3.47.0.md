# 3.47.0

- **Files app as your file manager, in CuteOS colours.** Files (files.community, open source) has tabs, a dark sidebar with pinned folders and drives, and a command bar - the look of the KernelOS screenshot. CuteOS installs it, writes the CuteOS palette into its settings and sets it as the file manager for folders and Win+E.
- **CuteTool > Appearance > File manager**: `Files app, CuteOS look` installs/re-applies it, `Back to File Explorer` undoes the default (Files stays installed). The Files colour changes use the Windows accent colour CuteOS already sets.
- **Check CuteOS** has a new row for it.
- Safe by design: per-user registry only (the same change as Files' own Settings > Advanced switch); if Files is uninstalled, Files puts File Explorer back by itself. A failed download is logged (`C:\ProgramData\PUPPYOS\files-app.log`) and File Explorer stays.
- Good to know: some programs (and system file pickers) still open File Explorer. Files is a WinUI app, so it will use more memory than Explorer while open (not measured).
- **Games & apps > Close while a game runs**: new `Add running app...` and `Add .exe file...` buttons (like the Games list). The running-app list also shows tray/background programs (OneDrive, Discord, launchers). The note now explains that a launcher the game needs is kept, and `!` before a name (for example `!steam`) closes it anyway.
