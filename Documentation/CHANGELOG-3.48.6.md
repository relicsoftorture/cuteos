CuteOS / CuteTool 3.48.6

- Refresh CuteTool's visual system and device-affinity workspace, including connected HID/input controllers, search, CPU topology, IRQ priority and responsive layouts.
- Update the NVIDIA profile and fix Profile Inspector GUI process handling, import-result reporting and stale exit codes.
- Require administrator elevation for CuteTool and repair the elevated logon task.
- Add health diagnostics, configuration baselines, driver maintenance and reversible latency experiments.
- Add the shared nine-value MMCSS scheduler profile with readback and exact restore of prior values. Keep Audio/Pro Audio priorities, CPU scheduling (0x2A), and RX/NDIS/RSS configuration unchanged.

MMCSS is experimental: no physical-PC latency or frametime gain has been measured. Reboot after applying it, benchmark, and use Restore to revert on an existing installation. This release does not reinstall missing native Windows Start components.
