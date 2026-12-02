# PUPPYOS 2.7.0

## TraySense now actually autostarts

`Install-Extras.ps1` registered the TraySense logon task with the PowerShell ScheduledTasks module
(`New-ScheduledTaskAction` / `New-ScheduledTaskPrincipal` / `Register-ScheduledTask`). Two problems
with that:

1. Every other task in this playbook is created with `schtasks.exe`, and those work. The module path
   depends on the principal resolving in whatever context the playbook runs in, and on the module
   loading at all on a heavily debloated image.
2. The call sat inside the same `try` block as the TraySense install, so a failure there left the exe
   copied and looking installed, with no task - **and skipped the PawnIO install below it**, which is
   what CPU temperature needs.

Both fixed. The task is now created with
`schtasks /create /tn "\PUPPYOS\TraySense" /tr "<exe>" /sc onlogon /delay 0000:20 /rl highest /f`,
verified with `/query`, and wrapped in its own try/catch so PawnIO is independent of it. No `/ru` is
passed on purpose: without it the task belongs to the account running the script, which is the
interactive user - passing `/ru` for an interactive account would require a stored password. If the
task still cannot be created, it falls back to a Startup folder shortcut.

## New `Executables\Fix-TraySense.ps1`

Standalone and safe to re-run. Finds TraySense.exe (Program Files, the x86 and LocalAppData
equivalents, the `%ProgramData%\PUPPYOS` staging copy, or a running process), prefers the Program
Files copy, creates and verifies the logon task, falls back to a Startup folder shortcut, removes the
shortcut if the task later works so both routes never launch it twice, and starts TraySense
immediately so no reboot is needed. `-UseStartupFolder` forces the shortcut route, `-Remove` undoes
both, `-ExePath` overrides the search. Log: `%ProgramData%\PUPPYOS\traysense.log`.

It also runs from the `PUPPYOS\Startup` logon task as step 5, so the autostart self-heals on machines
where the original registration failed.

## Startup chain

`PUPPYOS-Startup.bat` is now NVIDIA profile -> xHCI IMOD -> `:affinity` -> `:shell` -> `:traysense`
-> `:done`, with every skip path falling through to the next step.

Not live-tested on Windows.
