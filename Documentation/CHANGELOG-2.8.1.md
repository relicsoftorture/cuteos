# PUPPYOS 2.8.1 - the folder lockdown was denying LocalSystem

v2.8.0 got the tasks registered and firing. They then failed on file permissions:

```
boot.log    Access to the path 'C:\ProgramData\PUPPYOS\Set-InterruptAffinity.ps1' is denied.
startup.log Access to the path 'C:\ProgramData\PUPPYOS\the old taskbar tool.ps1' is denied.
```

## Cause

`20-startup.yml` locked the folder down with:

```
icacls "%ProgramData%\PUPPYOS" /inheritance:r /grant:r "*S-1-5-18:(OI)(CI)F" "*S-1-5-32-544:(OI)(CI)F" "*S-1-5-32-545:(OI)(CI)RX" /T
```

`/inheritance:r` together with `/T` strips the inherited ACEs from every child **file**, while the
`(OI)(CI)` object- and container-inherit flags only mean anything on a container. So the replacement
grant never landed on the files and they were left with no usable ACE - LocalSystem included. The
output was sent to `>nul 2>&1`, so nothing complained.

The giveaway in the logs: `PUPPYOS-Boot.bat` and `PUPPYOS-Logon.bat`, created *after* that command,
were read fine because they inherit from the folder. Only the files the `/T` pass touched broke.

## Fix

Set the ACEs on the folder, then reset the children so they inherit them:

```
icacls "%ProgramData%\PUPPYOS" /inheritance:r /grant:r "*S-1-5-18:(OI)(CI)F" "*S-1-5-32-544:(OI)(CI)F" "*S-1-5-32-545:(OI)(CI)RX"
icacls "%ProgramData%\PUPPYOS\*" /reset /T /C /Q
```

Standard users still only get read and execute, so the original intent is intact.

`PUPPYOS-Repair.ps1` gains a permissions stage that runs before everything else: it tries to read
every file in the folder and checks each `.ps1` for a SYSTEM ACE, and only if something is wrong does
it `takeown` and re-apply the ACLs the correct way, then re-tests and reports anything still
unreadable.

## RWEverything: hash mismatch, not installed

```
downloaded via iwr
SHA-256 mismatch (1054867100d3a31531789147db223809faf0ea4aa4900c90fe7cfdceaaa407f4), file discarded
```

Refusing to install was correct - this is a plain-HTTP download. But the script now reports the file
size and first four bytes so the two cases can be told apart:

- not starting `50 4B` ("PK") means it is not a zip at all, so the connection returned an error page
  or was intercepted;
- a valid zip with the wrong hash means the pinned value is stale or wrong, which is the likelier
  explanation here. That pinned hash was flagged as unverified when it was added.

New `-RwSha256 <hash>` parameter accepts a specific hash after independent verification. Without it
the script will not install an unpinned binary, and it says so rather than carrying on silently.

Not live-tested on Windows.
