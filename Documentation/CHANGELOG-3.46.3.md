# CuteOS 3.46.3

Matches CuteTool 3.46.3.

- Windows Update is now also paused for about 100 years (36500 days), the same way the Settings app pauses it. CuteOS already disabled the update services and policies; this adds the pause on top. Log: `ProgramData\PUPPYOS\pause-updates.log`.
- The playbook no longer requires "no pending updates". AME Wizard showed an "Uninstall Updates" screen that crashed ("Sequence contains no elements") on PCs with pending updates; CuteOS turns Windows Update off anyway, so the check only got in the way.
