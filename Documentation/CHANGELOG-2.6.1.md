# PUPPYOS 2.6.1

New top-level `Manual\` folder, for BIOS work that the playbook does not and should not automate.

- `Manual\nvram.txt` - the supplied NVRAM dump with four settings changed and nothing else touched.
  Verified at byte level: same file size, 8 differing lines, 4 asterisks moved. The commented-out
  SR-IOV question that sits inside the Re-Size BAR block was deliberately left alone.
    - 895 DMI Gen3 ASPM: ASPM L1 -> Disabled
    - 2B84 Re-Size BAR Support: Enabled -> Disabled
    - 18 Enhanced Multi-Core Performance: Auto -> Disabled
    - 90 Bi-Directional PROCHOT: Disabled -> Auto
- `Manual\BIOS-Import.bat` - exports a backup to `nvram-backup.txt` first and refuses to import if
  that backup fails, requires typing YES, and prints how to roll back.
- `Manual\BIOS-Export.bat` - timestamped export.
- `Manual\Get-SCEWIN.ps1` - fetches the SCEWIN binaries from MSI Center. Untested; see below.
- `Manual\README.md` - which three of the four changes can be done in the BIOS UI with no risk,
  why the SCEWIN version must match the dump, and why a re-export is needed after a BIOS flash.

SCEWIN itself is **not** bundled: it is AMI proprietary, not redistributable, and ships only inside
MSI Center. The upstream SCEHUB project does not host the binaries either, for the same reason. This
sandbox cannot reach MSI's download server or GitHub release assets, so the binaries could not have
been fetched here even setting licensing aside.

No playbook behaviour changed in this version. Not live-tested on Windows.
