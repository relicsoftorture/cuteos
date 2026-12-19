# 3.47.1

- **Files**: the "Files is running as administrator" notice is no longer shown on every start. CuteOS runs with UAC off, so every program counts as administrator, and Files turns drag and drop off for an administrator token. That limit is inside Files; it cannot be lifted without turning UAC on, which CuteOS does not do. Cut / copy / paste work as normal, and CuteTool > Appearance > `Back to File Explorer` gives you Explorer (with drag and drop) again.
- To hide the notice on an existing install, click `Don't show again` in it once, or press `Files app, CuteOS look` in CuteTool > Appearance.
