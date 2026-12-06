# PUPPYOS 3.36.0

- Adds native PUPPYTOOL-themed Autoruns, CPU scheduler and device interrupt-affinity windows.
- Autoruns lists common Run/RunOnce registry entries, Winlogon/AppInit values and Startup-folder items, with reversible disable/restore actions.
- CPU scheduler exposes the ReservedCpuSets and SmallProcessorMask settings with backup/restore and reboot notice.
- Interrupts exposes PCI-device MSI support/message limits and documented interrupt affinity policy/processor masks, with per-device backup/restore.
- These advanced system changes are opt-in and are not applied automatically.
