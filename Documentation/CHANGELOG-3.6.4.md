# PUPPYOS 3.6.4 - Hyyote removed, config back to 3.4.0

Configuration is identical to 3.4.0 (the build in use all evening without the freezing) except
that 20-startup.yml also copies the rescue/revert helpers to C:\ProgramData\PUPPYOS.

## Likely root cause: Hyyote's drivers.bat

`Services\Null Start = 4` disables null.sys, which provides the NUL device. Without it, anything
that opens NUL fails with "The system cannot find the file specified":
- every `>nul` in a batch file (PUPPYOS-Logon/IMOD/Startup.bat at each logon - the repeating error)
- Rust's `Stdio::null()` - Discord's updater, "os error 2"
- Chromium child processes - Helium

The same set also disabled Windows Firewall on all profiles, set `ProtectionMode = 0`, clamped the
core-parking ranges to 0, set `TdrLevel = 0` (no GPU hang recovery), and added 91 NVIDIA
resource-manager overrides and several kernel scheduler overrides. All reverted.

## Launchers

All PUPPYOS-*.bat launchers now elevate via PowerShell with no `>nul`. The old ones began with
`net session >nul`, which fails without the NUL device - so the earlier rescue/revert launchers
most likely never ran.

## PUPPYOS-Revert-Hyyote

399 entries: 49 to their 3.4.0 value, 79 to the stock Windows value (incl. 10 service start types),
260 deleted, 10 left alone (stock-identical or low impact), plus the desktop "Idle" menu key.
Backup + `-Restore`, `-WhatIfOnly`. Reboot afterwards.
