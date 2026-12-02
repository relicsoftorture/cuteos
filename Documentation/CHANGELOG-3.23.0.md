# PUPPYOS 3.23.0

- CRU: the PUPPYOS XG270 fastscan profile is imported automatically (EDID override on the connected
  XG270, like CRU's Import), at install and from PUPPYTOOL > Tools > CRU. Keep/revert window with a
  20 s auto-revert; backup of an older override; Manual\CRU\Undo-CRU-Profile.bat.
- Discord Fixer and the Discord optimizer removed (install, Manual folder, PUPPYTOOL tools); old
  Fixer files / shortcut are cleaned up. Discord itself stays.
- Auto sign-in is on by default (no toggle): set up at the first sign-in - no password = automatic,
  otherwise asked once and stored as an encrypted LSA secret. Manual\Auto Sign-In removed.
- Check PUPPYOS: auto sign-in, CRU profile.
