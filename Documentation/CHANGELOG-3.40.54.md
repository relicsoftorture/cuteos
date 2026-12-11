# CuteOS 3.40.54

- **Win+R no longer shows "Critical Error - your Start menu isn't working".** The Windows key is now fully swallowed after our Run box opens, so Windows never sees a lone Windows key.
- **winver opens the CuteOS About window reliably.** CuteTool now switches it on after the new CuteShell arrives (before, it could run against the old version and fail silently). `cuteshell status` shows whether it is on.
- **PowerShell now uses the CuteOS colours** instead of its blue background (its own console settings and its Start menu / Win+X shortcuts are patched; originals are kept as `.cuteos-backup`).
- **New optional setting `theme.classic_colors`** (off by default): dark list/edit backgrounds for old programs such as Registry Editor. Experimental, easy to undo (set 0 and apply).
- cmd keeps the CuteOS palette: near-black background, soft lavender-white text.
