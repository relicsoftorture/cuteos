# CuteOS 3.46.0

Matches CuteTool 3.46.0. No system changes in the playbook itself.

- CuteTool menus are sorted by topic: new **Display** category (Display profiles, Display editor, Scaling & modes, Wallpaper, Desktop icons) and a **Developer** category (Path, Hosts, Port owners, Registry jump). Lock screen sits next to Sign-in; Restore points and Windows features are under System.
- CuteTool tweaks list: new **Display** category (GPU scheduling, windowed-game optimizations, fullscreen optimizations, 100% scaling base, GPU reset delay, Miracast). These are values CuteOS already sets, so they show as "on" after install and can be switched individually.
- CRU/README.md: menu path is now Display > Display editor.
- XG270 display profile: the default applied at install is now `fastscan-only` (Hyyote's DisplayID-only profile gave a black screen; cause not confirmed). Hyyote's profile stays selectable in CuteTool > Display > Display profiles. New diagnostic profile `XG270-PUPPYOS-240-basetiming-test.bin` puts the same timing in the base EDID block too.
- UI refresh: higher-contrast palette, cards with a header bar and gradient, striped tables with coloured On/Off and verified status, bigger default window, active category highlighted in the sidebar.
- Scrollbars: every native list, table and text box gets Windows' dark scrollbar; the mouse wheel now scrolls lists inside a page (before, the page took every wheel turn). CPU scheduler grids show every core with no inner scrollbar.
- Menus: Appearance now also holds Wallpaper, Lock screen, Taskbar, Tray icons and CuteShell.
- GitHub updates: the HUD no longer hides when one of CuteTool's own windows takes the focus, an embedded page can no longer be TopMost, and after an update restart the HUD reopens on the same page.
- Discord input is now part of Thread boost: it is paused all the time while Thread boost is on (push-to-talk and Discord keybinds stop working; switch it off on the Discord input page).
- New **Files > Archive downloads** page: moves everything in Downloads into a folder named `old` on the Desktop (created on the first run, reused after that). Items are moved, not deleted; a name already in `old` gets " (2)"; unfinished downloads and files changed in the last 30 seconds stay; the last move can be undone.
