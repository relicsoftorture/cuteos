# CuteOS 3.43.0

## New
- **Display editor** (CuteTool > Hardware): a CRU-style EDID editor built into CuteTool. Detailed, standard and established timings, range limits, CTA/DisplayID extension blocks, FreeSync range, a timing calculator (manual / CVT / CVT-RB / CVT-RB2), import and export (.bin / .reg), Apply with a 20 s automatic revert, and backup/restore.
- **Scaling and modes** (CuteTool > Hardware): Windows resolution, refresh rate, orientation, primary display, DPI scale and GPU scaling mode in one page, with a 15 s revert.
- Always-visible scroll bar on every page, plus PageUp / PageDown / Home / End.
- The window now fits the work area of the screen it opens on.

## Appearance
- **Windows dark mode** option (Fonts and effects). This is what darkens File Explorer's file list, command bar and menus.
- Explorer and old tools (Registry Editor, MMC, System Information, Resource Monitor, Performance Monitor, msconfig, dxdiag, Character Map and more): trees, lists, list headers, edit boxes, status bars and scroll bars are themed, and new panes are picked up within a few seconds.
- Built-in looks use a fully clear taskbar by default.

## Fixes
- Display driver restart after an EDID override is more reliable.

## Notes
- Programs that run as administrator (Registry Editor started as admin) can only be themed when CuteShell runs as administrator too; the CuteShell log says so if a program refuses.
- Not touched: games, launchers and anti-cheat processes, and nothing is themed while a fullscreen app is in front.
