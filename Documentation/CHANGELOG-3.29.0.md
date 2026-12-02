# PUPPYOS 3.29.0

## Newest PUPPYTOOL
- Each playbook release ships the PUPPYTOOL of the same version, which is always the newest. The release build now fails if the copy is older.
- After installing, PUPPYTOOL asks once for your GitHub token. Saving it pulls the newest PUPPYTOOL from GitHub right away, then keeps it updated.
- Without the token, nothing can download from the private repos.

## PUPPYTOOL 3.29.0
- **Tools > PUPPYTRINITY:** installs and auto-updates the art finder from relicsoftorture/trinity.
  - Installs to %LOCALAPPDATA%\Programs\PUPPYTRINITY, with a Start menu shortcut.
  - Checks for updates on every update check and when you click the button.
  - Never replaced while it's open or while a game runs. The checksum is verified before installing.
- **Tools > Restart64** (next to CRU): restarts the graphics driver so CRU changes apply without a reboot.
  - Blocked while a game runs.
  - Afterburner profile 1 is re-applied afterwards.
- **Fix:** one failed update check no longer shows "Last check failed" forever.
