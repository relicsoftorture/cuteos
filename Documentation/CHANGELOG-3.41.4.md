# CuteOS 3.41.4

## Bug fixes
- Native Display Manager opens again. The window script gave its "Restore backup" button the same name as its `-Undo` switch (PowerShell names are not case-sensitive), which stopped the script just before the window appeared.
- The installer now deploys `DisplayManager.ps1`, and CuteTool starts it in its own elevated PowerShell window (included since 3.41.2 and 3.41.3).
- The Display Manager status line and timing details no longer show garbled characters in Windows PowerShell 5.1.

## Validation
- CI builds the whole Display Manager window headless on Windows PowerShell 5.1 (`-SelfTest`) and checks that no script assigns the name of a `[switch]` parameter.
- The bundled XG270 profiles still decode to 1920x1080 at exactly 240.000 Hz.
- Applying a profile to a real monitor still needs a real CuteOS installation to verify.
