# PUPPYOS 3.11.0

- **IMOD replaced:** xHCIImodDisable.exe (your Release.zip, with WinRing0x64 and InpOutX64) is bundled
  in Executables\IMOD, copied to C:\Windows\IMOD and run with -silent at every logon by
  PUPPYOS-IMOD.bat (all-users Startup shortcut, unchanged). RWEverything and imod.ps1 are removed;
  C:\Windows\rwe from older versions is deleted.
- The vulnerable driver blocklist stays OFF - both drivers need it.
- Check PUPPYOS reads the tool's own log (%LOCALAPPDATA%\xHCI IMOD\Log.txt).
