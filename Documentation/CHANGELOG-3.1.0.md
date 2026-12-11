# PUPPYOS 3.1.0 - real MSI limits, StartAllBack instead of the CuteOS taskbar

## MSI message limits are written as numbers now

3.0.0 "maxed" the limit by deleting `MessageNumberLimit`. Functionally that is uncapped, but
GoInterruptPolicy shows nothing rather than `8/8`, and the log line `limit=max` was hiding the fact
that no number was being written at all. Fair complaint.

The per-device maximum is not in the registry - it is in the PCI capability structure - so it is now
read out of PCI config space with the bundled RWEverything, which is already there for the IMOD step:

```
RPCI16 <bus> <dev> <fun> <offset>
  status 0x06 bit 4   capabilities list present
  cap ptr 0x34        walk the chain
  cap ID 0x05  MSI    Message Control bits 3:1 = Multiple Message Capable, encoded as log2
  cap ID 0x11  MSI-X  Message Control bits 10:0 = Table Size - 1
```

MSI-X is why odd counts like your NVMe's 17 exist at all; plain MSI can only report a power of two,
so 8 for the xHCI controller is MSI and 32 / 17 come from MSI-X tables.

Bus/device/function come from `DEVPKEY_Device_BusNumber` and `DEVPKEY_Device_Address`. The log now
shows `limit=8 (hw max)` instead of `limit=max`. `-MessageLimit <n>` still forces a value,
`-NoProbe` goes back to removing the cap, and if Rw.exe is missing or a read fails that device falls
back to removal and says so. RwDrv is stopped and deleted after probing, same as the IMOD step.

## The shell is StartAllBack

`the old taskbar tool.ps1` is gone, replaced by `Fix-Shell.ps1`, and it no longer uninstalls StartAllBack -
it installs it. The CuteOS taskbar is switched off at
`HKCU\Software\the old taskbar tool\{Taskbar,Start}\Enabled = 0`; the old taskbar tool itself is left running for its
other features.

Order: disable the CuteOS taskbar, install StartAllBack, apply the configuration, restart Explorer once.

The supplied configuration is applied in full, with two deliberate changes:

- **`TaskbarStyle` is removed**, so the taskbar uses the default visual style instead of
  `Plain8.msstyles`. `AlterStyle` is left at `Plain8.msstyles`, since that is the overall restyle
  rather than the taskbar one.
- **Taskbar clear**: `TaskbarBlur = 0` (overridable with `-TaskbarBlur 0..3`),
  `TaskbarTranslucentEffect = 1`, `TaskbarColor = 0`.

Applied with `Set-ItemProperty`, not a `.reg` import: the exported `CustomColors` value contains
literal newlines, which regedit cannot re-import. Deliberately not applied from the export:
`UpdateCheck` (a timestamp), `WinBuild` / `WinLangID` (StartAllBack writes those itself), and the
`Cache`, `Taskbaz`, `Recolor` and `DarkMagic` subkeys - `Taskbaz` in particular holds
monitor-specific toolbar geometry that should not be transplanted.

`Fix-Shell.ps1 -ConfigOnly` reapplies the settings without touching the install.
`-Again` forces the Explorer restart.

## StartAllBack installer

Not bundled: it is paid software, and this build environment cannot reach startallback.com. Drop
`StartAllBack_x.x.x_setup.exe` into `Executables\StartAllBack\` and applying the playbook copies it
to `%ProgramData%\PUPPYOS\StartAllBack`, where `Fix-Shell.ps1` finds and installs it silently. It
tries `/elevated /silent`, `/silent`, `/S`, then Inno-style switches, and verifies by checking for
the install rather than trusting an exit code, because the switches are not publicly documented.

Without an installer present it applies the configuration only and says so in `shell.log`.

Not live-tested on Windows.

---

# 3.1.1 - two stale steps removed from apply

`extras.log` from a real apply showed both still firing:

```
RWEverything FAILED: SHA-256 mismatch (77f82f5e...), file discarded
TraySense logon task FAILED: ERROR: No mapping between account names and security IDs was done.
```

- The RWEverything download block is deleted from `Install-Extras.ps1`. It is bundled now, so that
  code could only ever log a failure. (Note the hash differed again - a third value - confirming the
  host returns a varying HTML page.)
- The TraySense logon task is no longer created in `Install-Extras.ps1`. At apply time AME runs as
  the machine account, so `schtasks /sc onlogon` cannot resolve a UserId. `Fix-TraySense.ps1`,
  running later inside a real user session from `\PUPPYOS\Logon`, creates it without trouble - the
  logs confirm it did exactly that at 18:22:21.
