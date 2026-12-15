# CuteOS 3.41.1

## Bug fixes
- Synchronize the bundled CuteShell with CuteTool, including file-name indexing, scrollable file results, and Run support for Control Panel applets and MMC snap-ins.
- Ensure the CuteTool Advanced Uninstaller script is deployed during installation.
- Correct Helium detection for per-user installs and make the default taskbar shortcut resolve the installed executable.
- Build the Desktop power plan from Balanced when available, keeping it separate from the Low Latency plan.
- Correct the remaining CuteTool Intelligence label in the bundled UI.

## Validation
- PowerShell parsing and playbook reference checks pass.
- CuteShell release build and CuteOS package build pass in GitHub Actions.
- A real CuteOS installation is still required to verify hardware-specific behavior and the final taskbar/Helium behavior.
