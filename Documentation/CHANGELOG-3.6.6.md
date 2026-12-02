# PUPPYOS 3.6.6

- Hyyote's values restored (13-hyyote-tweaks.yml, as in 3.6.3: the 3.5.0 file with the three
  corrections - UserPreferencesMask REG_BINARY, ShortcutNameTemplate "%s.lnk",
  DisableVsyncLatencyUpdate 1).
- ONE value left out: Services\Null Start=4 (Hyyote's drivers.bat). It disables the NUL device, which
  makes every '>nul', Discord's updater ("os error 2") and Chromium child processes fail with
  "The system cannot find the file specified". Hyyote's own older collection sets it to 1.
- Everything else as 3.6.5 (no shell fixer, no repair script, no scheduled tasks, fixed affinity).

Supported builds (AME refuses others): 22621, 22631, 26100, 26200, 26300, 28000.
The optional BBR2 network tweak only applies on 22621.
