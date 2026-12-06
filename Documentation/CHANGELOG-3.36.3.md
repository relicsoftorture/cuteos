# PUPPYOS / PUPPYTOOL 3.36.3

- Keeps Autoruns under **Tools → System Tools**.
- Keeps CPU Scheduler and Interrupt Affinity under **Config → CPU & Interrupt Scheduling**.
- Narrows Autoruns to standard Run/RunOnce registry entries and Startup folders. Winlogon core values and broad AppInit settings are excluded to avoid presenting unrelated, sensitive registry values as ordinary startup entries.
- Registry startup entries are disabled by moving their values out of the active Run/RunOnce key, and can be restored by the tool. Startup-folder entries are renamed with a reversible `.puppy-disabled` suffix.
- Includes the existing native PUPPYTOOL-themed scheduler and device interrupt-affinity windows.
