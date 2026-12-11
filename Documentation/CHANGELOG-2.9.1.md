# PUPPYOS 2.9.1

Three things the install logs settled.

## Confirmed: AME applies the playbook as SYSTEM

`extras.log` named the account outright:

```
TraySense FAILED: No mapping between account names and security IDs was done.
(7,33):UserId:WORKGROUP\CUTEOS$
```

`WORKGROUP\CUTEOS$` is the **machine account** - what LocalSystem presents as. So AME Wizard's
"current user elevated" is actually SYSTEM here, and `$env:USERDOMAIN\$env:USERNAME` resolves to a
computer account that cannot own an interactive logon task. That is the single cause of both the
`\PUPPYOS\Startup` and the TraySense task failures, and it confirms the well-known-SID XML approach
in 2.8.0 was the right answer rather than a workaround.

## RWEverything: the file was never the file

```
downloaded 6918 bytes, first 4 bytes 3C21646F, SHA-256 02f4977684979275...
```

`3C 21 64 6F` is `<!do` - an HTML page. Three attempts produced three different hashes, all HTML, so
the pinned hash was never going to match: the host is serving a page at that path, not the archive.

The downloader now tries HTTPS before HTTP, checks the zip magic and that `Rw.exe` is actually inside
the archive before trusting anything, and prints the server's page `<title>` when it gets HTML so the
cause is visible rather than guessed.

New `-RwZip <path>` installs from an archive downloaded by hand, which is the recommended route: the
operator picked the file, so no hash pin from this playbook is involved. `-RwSha256 <hash>` remains
for accepting a network download after independent verification. Without one of those, a structurally
valid but unpinned archive is still **not** installed - `RwDrv.sys` is a kernel driver.

## Affinity backup is merged, not overwritten

`affinity-backup.json` is now merged on write, keeping the earliest recorded value for each device.
An existing backup holds the genuine pre-PUPPYOS state; overwriting it with a fresh read would record
the playbook's own changes as the "original" and quietly make `-Revert` a no-op.

This matters right now: an earlier run of the old script pinned the GPU to CPU 1
(`SET GPU: NVIDIA GeForce RTX 3060 Ti -> CPU 1`). The 2.9.0 script sets the GPU back to
`DevicePolicy = 0` and deletes its `AssignmentSetOverride`, so that is undone on the next run.

## Verified working from the same logs

- ACL repair: "all files in the folder are readable again."
- `\PUPPYOS\Boot` and `\PUPPYOS\Logon` registered and fired.
- `the old taskbar tool.ps1` ran: the old taskbar tool found and running, the empty HKLM Run entry corrected to
  `"C:\Program Files\base\the old taskbar tool.exe"`, StartAllBack confirmed absent, Explorer restarted once.

Not live-tested on Windows.
