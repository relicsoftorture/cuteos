# PUPPYOS 2.2.0 changes

- New stage `puppyos/10-extra-tweaks.yml`: 68 registry values from the supplied extra config that were not already in the playbook (49 identical values skipped), plus `fsutil quota disable`, deleting `HyperStartDisabled`, disabling the LanguageComponentsInstaller task, and the disk write-cache loop (`Apply-Disk-Extras.ps1`).
- Overwritten with the extra values at the user's request (in place in the CuteOS stages): `Win32PrioritySeparation` 36 (0x24) -> 37 (0x25) in `base/06-performance.yml`, and `SvcHostSplitThresholdInKB` 4294967295 -> 3333333333 in `base/08-tweaks.yml`.
- New stage `puppyos/20-startup.yml` + `PUPPYOS-Startup.bat`: copies files to `%ProgramData%\PUPPYOS` (ACL-restricted) and registers a logon task that imports `PUPPYOS-Base.nip` via NVIDIA Profile Inspector (`-silentImport`) and disables xHCI IMOD via the bundled PC-Tuning script and RWEverything.
- `PUPPYOS-Base.nip`: 25 settings, latency first, then visuals.
- Not live-tested on Windows.
