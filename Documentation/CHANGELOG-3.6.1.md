# PUPPYOS 3.6.1

Two fixes found by reading the 3.6.0 apply log, plus the NIC driver ordering.

## 1. Removed 17 silently-conflicting values from `13-hyyote-tweaks.yml`

Lines 392-408 of that file were a contiguous tail block that got appended **past** the conflict
filter when it was generated. Every one of them overrode a deliberate CuteOS value. The
standing rule is that playbook values win, so all 17 are gone.

The log caught one of them as a hard error:

```
[Error | 22:26:24] RegistryValueAction failed to add value 'USERPREFERENCESMASK'
                   in key 'HKCU\CONTROL PANEL\DESKTOP'
[OverflowException] Value was either too large or too small for a UInt32.
```

It was typed `REG_DWORD` with eight bytes of binary data. CuteOS already sets it correctly as
`REG_BINARY`. The other 16 failed silently, which is worse. The ones that mattered:

| value | was overriding | why it mattered |
|---|---|---|
| `TdrDelay` / `TdrDdiDelay` = 0 | nvrx's 8 | 0 shortens the GPU watchdog instead of lengthening it - the opposite of the intent, and a black-screen/TDR-reset risk under load |
| `DisableVsyncLatencyUpdate` = 0 | extra's 1 | reverted an extra latency tweak |
| `PerfCalculateActualUtilization` = 0 | extra's 1 | reverted an extra latency tweak |
| `MaximumSharedReadyQueueSize` = 4 | extra's 1 | scheduler queue sizing |
| `SerializeTimerExpiration` = 2 | CuteOS's 1 | timer coalescing |
| `FeatureSettingsOverride(Mask)` = 0x20000003 | CuteOS's 3 | mitigation bits |
| `ShortcutNameTemplate` = `\` | CuteOS's `"%s.lnk"` | garbled extraction, would break shortcut naming |
| `VisualFXSetting` = 2 | CuteOS's 3 | cosmetic |
| `GameDVR_*` (3 values) | CuteOS's | moot - capture is already off via `AppCaptureEnabled=0` and the `AllowGameDVR` policy, both verified present |

Two were kept, corrected:

- `EnableScriptBlockInvocationLogging` - was `REG_SZ ""`, now `REG_DWORD 0`. Not a conflict, just malformed.
- `fDenyTSConnections = 1` - **kept as an explicit PUPPYOS override, not Hyyote's.** CuteOS sets it
  to 0, which leaves the RDP listener enabled, and nothing in the playbook disables `TermService`
  (checked - no reference anywhere). The "Disabling RDC" task only removes the client feature. Set
  it back to 0 if you actually use RDP.

13-hyyote: 407 -> 398 actions. The playbook now has **exactly one** order-aware value conflict,
and it is that documented RDP line.

## 2. NIC driver now installs first, and the tweaks survive future driver updates

Your NIC is a **Realtek Gaming 2.5GbE Family Controller**. Reordering alone would not have fixed
this, for two reasons:

- **The playbook bundles no NIC driver.** It never installed one, so there was nothing to reorder.
- **CuteOS's NIC tweaks are conditional.** All 79 of them are applied as
  `if (Get-ItemProperty -Name X) { Set-ItemProperty ... }` against whichever
  `Class\{4d36e972-...}\NNNN` instance key exists at apply time. A driver install writes a *new*
  instance key from the INF's own `AddReg` defaults, so the values are not merely overwritten -
  the "only if it already exists" guard can skip them entirely. The interrupt affinity lives under
  `Enum\<InstanceId>\Device Parameters`, and the instance ID changes on re-enumeration too.

So reordering would have fixed this install and broken again on your next Realtek update. Both
halves are now covered:

**`puppyos\01-nic-driver.yml`** - the first task in `custom.yml`, before `base\01-setup.yml`.
Runs `Install-NicDriver.ps1`, which `pnputil /add-driver /install`s every `.inf` under
`Executables\NicDriver\`, then waits up to 90s for the Ethernet link to come back (later tasks
download things). No driver is bundled - drop yours in and repackage; see
`Executables\NicDriver\README.txt`. With no `.inf` present it logs and exits 0, never blocking an
install. Log: `C:\ProgramData\PUPPYOS\nic-driver.log`.

**`Executables\Apply-NicTweaks.ps1`** - writes all 79 of CuteOS's NIC values **unconditionally** to
every physical Ethernet instance key, so a freshly created key gets them too. Values are CuteOS's
own, extracted verbatim from `base\13-network.yml` - nothing invented. Only physical adapters
(`InterfaceType 6`, matched by `NetCfgInstanceId` against `Get-NetAdapter -Physical`) are touched,
so WAN miniports and virtual adapters are skipped. Idempotent: with nothing to change it writes
nothing and does not bounce the adapter. It then reruns `Set-InterruptAffinity.ps1 -Again` to
re-pin the NIC to CPU 3. Log: `C:\ProgramData\PUPPYOS\nic.log`.

**`\PUPPYOS\NicDriverGuard`** - a scheduled task registered from XML as `S-1-5-18`, triggered by
`Microsoft-Windows-UserPnp` event 20001/20003 (driver install completed) with a 45s delay and
`IgnoreNew`. Fires `Apply-NicTweaks.ps1` after **any** future driver install, so this stays fixed
without you remembering anything. Registered by `puppyos\31-nic-guard.yml` and re-registered by
`PUPPYOS-Repair.ps1`, which now also runs the NIC pass as step 5b.

To re-apply by hand at any time:

```
powershell -NoProfile -ExecutionPolicy Bypass -File C:\ProgramData\PUPPYOS\Apply-NicTweaks.ps1
```

## Log items that are NOT problems

Checked and benign, so that the next log read is quicker:

- `0x800F080C` (x8) - `CBS_E_FEATURE_NOT_PRESENT`. DISM disabling features not installed on a debloated image.
- exit 87 (x2) - DISM, unrecognised feature name. Same cause.
- exit 128 (x3) - `schtasks` on a task that does not exist. Already removed.
- power plan import exit 1 - GUID already present; the fallback line imported it.
- `reg delete ... HyperStartDisabled` exit 1 - value was not there.
- `bcdedit /deletevalue useplatformclock` **and** `useplatformtick` both "Element not found" -
  neither was set, which is the state you asked for ("keep CuteOS's"). CuteOS's intent is to delete
  both, so the result is correct; it just has nothing to delete. `disabledynamictick yes` applied.
- 96 of the 102 empty `REG_SZ` values a type sweep flagged are intentional (`NullFile`,
  `HasLUAShield`, `SeparatorBefore`, `NoOpenWith`, 7-Zip shell defaults, blocked shell-extension
  GUIDs). Only the Hyyote ones above were real.

## Verification

25 YAML files parse. 2600 actions. 24 tasks, all resolving. One intentional value conflict.

## Worth a look, not changed

CuteOS sets `*RscIPv4 = 1` and `*RscIPv6 = 1` (Receive Segment Coalescing), which trades latency
for throughput, while correctly setting `*UdpRsc = 0`. Fortnite and Valorant are UDP, so the TCP
ones mostly do not sit in your hot path - but if you want them off, say so and they move to a
PUPPYOS override like the RDP line. Same for `*LsoV2IPv4/IPv6 = 1`.
