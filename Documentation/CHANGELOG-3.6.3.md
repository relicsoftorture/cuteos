# PUPPYOS 3.6.3 - back to 3.5.0, Opline removed, Hyyote restored

Config is now identical to 3.5.0 (the last build that worked) apart from three corrections to
Hyyote's values, checked against his `Pro1.bat` / `Pro2.bat`:

| value | 3.5.0 had (my extraction bug) | Hyyote's actual |
|---|---|---|
| `UserPreferencesMask` | REG_DWORD - failed to apply | REG_BINARY `9012038010000000` |
| `ShortcutNameTemplate` | `\` | `"%s.lnk"` |
| `DisableVsyncLatencyUpdate` | 0 (from Pro1) | 1 (Pro2 runs after Pro1) |

Removed: `14-opline-tweaks.yml`, `01-nic-driver.yml` + the `NicDriver` folder, `31-nic-guard.yml`,
`Apply-NicTweaks.ps1`, `Install-NicDriver.ps1`, and repair step 5b which re-registered the guard.

Kept from 3.6.x: the Set-InterruptAffinity fixes (bridge pinning opt-in, mouse -> CPU 2 /
NIC -> CPU 3), PUPPYOS-Rescue, and the new PUPPYOS-Revert-Opline.

## PUPPYOS-Revert-Opline

Run this on the current install. A playbook reinstall alone does not undo values already written.

- **A.** All 81 Opline registry values: 10 back to their 3.5.0 value (incl. all NVIDIA preemption
  values, which are Hyyote's), 43 back to the stock Windows value (mouse, keyboard, accessibility,
  Bluetooth policy, 20 service Start values), 28 deleted. NvTelemetryContainer, WlanSvc and
  vwififlt back to their defaults.
- **B.** Hyyote's 406 values re-applied (also restores the 17 the 3.6.1 cleanup removed).
- **C.** NIC: deletes `\PUPPYOS\NicDriverGuard`; on the Realtek key, CuteOS's values stay only where
  the driver defines them (`Ndi\Params`), the rest - written by 3.6.1 - are deleted. `-SkipNic`
  to leave it.

`-WhatIfOnly`, `-Restore <backup>`, `-Repin` (only once the system is stable).
