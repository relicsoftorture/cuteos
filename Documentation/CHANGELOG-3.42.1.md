# CuteOS 3.42.1

## Bug fixes
- CuteTool opens again after the window was minimised: it is no longer hidden when it loses focus while minimised, and the tray icon restores it at normal size.
- The mouse wheel now scrolls whatever is under the pointer on every page (Wallpaper, Taskbar, Looks and the other tool pages could not be scrolled).
- The window layout follows the size Windows actually gives the window, so nothing is cut off at the right edge after it grows for a tool.
- Interrupt affinity: the CPU chips and the selected-device card are no longer clipped, and the P-core and E-core rows fit on one line each.

## Validation
- CI checks the layout, the wheel scrolling on long pages, and that a minimised window comes back.
