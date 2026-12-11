# PUPPYOS 2.8.0 - the scheduled task never existed

## What was actually wrong

From a real apply log:

```
[Info | 16:20:23] Running cmd command 'schtasks /create /tn "PUPPYOS\Startup" /tr "..."
                   /sc onlogon /delay 0000:30 /rl highest /f' as the current user elevated...
[Process | Err] ERROR: No mapping between account names and security IDs was done.
[Process | Err] (17,8):UserId:
[Info] cmd instance exited with non-zero exit code: 1
```

`schtasks /sc onlogon` builds a task XML and puts the invoking account in `<UserId>`. AME Wizard
applies the playbook in a context where that account cannot be resolved to a SID, so the element
could not be written and **the task was never created**. `PUPPYOS-Startup.bat` has therefore never
run once, and everything behind it silently did nothing:

- xHCI IMOD disable
- interrupt affinity
- NVIDIA Profile Inspector base profile import
- the CuteOS taskbar / StartAllBack fix
- TraySense autostart

The scripts were all copied into `%ProgramData%\PUPPYOS` correctly, which is why they look installed.
The absence of `startup.log` in that folder is the tell.

## The fix

Tasks are now registered from XML with well-known SIDs, which require no name lookup and so cannot
hit this error, and the work is split by the context it actually needs:

| Task | Principal | Trigger | Does |
|---|---|---|---|
| `\PUPPYOS\Boot` | `S-1-5-18` LocalSystem | at startup, 1 min delay | xHCI IMOD disable, interrupt affinity |
| `\PUPPYOS\Logon` | `S-1-5-32-545` BUILTIN\Users, `HighestAvailable` | at logon, no UserId so it fires for any user, 30 s delay | NVIDIA profile import, CuteOS shell fix, TraySense |

Running the machine-wide half as LocalSystem is a correctness fix as well as a reliability one:
`HKLM\SYSTEM\CurrentControlSet\Enum`, where the interrupt affinity values live, does not reliably
grant Administrators write access, but SYSTEM always has it.

`PUPPYOS-Startup.bat` is replaced by `PUPPYOS-Boot.bat` and `PUPPYOS-Logon.bat`, and the old
`\PUPPYOS\Startup` task is deleted if present so the work cannot run twice.

## Everything now runs during the install

`20-startup.yml` no longer just registers a task and hope. It calls `PUPPYOS-Repair.ps1`, which
registers both tasks and then starts them with `schtasks /run` - under their registered principals,
so the boot half genuinely runs as SYSTEM and both tasks are proven to fire before the install
finishes.

## New `Executables\PUPPYOS-Repair.ps1`

Self-contained, so it also fixes an already-installed machine that cannot be re-imaged. It writes the
two .bat files itself, so it works on a system that only has the older PUPPYOS files.

1. Inventories every PUPPYOS script, RWEverything, TraySense, the old taskbar tool and all four task names, and
   says which are missing.
2. Installs RWEverything if absent (SHA-256 pinned, three download methods). The official host is
   plain HTTP, so a proxy or DNS filter blocks it - the script says so plainly instead of failing
   quietly, which is the likely reason `Rw.exe` was missing and the IMOD step had nothing to use.
3. Registers both tasks from XML and removes the broken old one.
4. Runs both immediately and prints the tail of each log.

`-ReportOnly` diagnoses without changing anything. `-SkipRun` registers without running.

## Also fixed from the same log

The wallpaper command in `base/01-setup.yml` had a stray trailing `}` with no matching brace:

```
[Process | Err] Unexpected token '}' in expression or statement.
[Info] PowerShell instance exited with error code: 1
```

So the desktop wallpaper was never applied. The brace is removed.

Not live-tested on Windows.
