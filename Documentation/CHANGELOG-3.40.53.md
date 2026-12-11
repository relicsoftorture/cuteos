# CuteOS 3.40.53

- **No more "Vain" or "Envy" names anywhere:** the base modules moved from `Configuration\vain` to `Configuration\base`, `Apply-Envy-Extras.ps1` is now `Apply-Disk-Extras.ps1`, and the PC is named `CUTEOS` (was `VAIN`) and the system drive label is `cuteos`. VainOS is credited in the README for registry values and tool ideas.
- Removed the old-install cleanup step and the three documents about the other product's playbook (merge checklist, taskbar analysis, taskbar troubleshooting).
- CuteTool: Auto-detect now skips CuteOS's own apps.
