# PUPPYOS 3.36.1

- Adds native PUPPYTOOL-themed windows for Autoruns, CPU scheduler and device interrupt affinity.
- Autoruns lists common Run/RunOnce registry entries, Winlogon/AppInit values and Startup-folder items, with reversible disable/restore actions.
- CPU scheduler exposes ReservedCpuSets and SmallProcessorMask with backup/restore and reboot notice.
- Interrupts exposes PCI-device MSI support/message limits and documented interrupt affinity policy/processor masks, with per-device backup/restore.
- These advanced system changes are opt-in and are not applied automatically.
- The PUPPYTOOL native C# build is validated by Windows CI using the same .NET Framework compiler used on the target OS.
