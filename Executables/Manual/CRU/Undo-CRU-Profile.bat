@echo off
:: Removes the PUPPYOS CRU profile (EDID override) from the XG270 - back to the monitors own EDID.
:: Run as administrator. Black screen? Plug the monitor into another port or use Safe Mode, then run this.
powershell -NoProfile -ExecutionPolicy Bypass -File "%ProgramData%\PUPPYOS\PUPPYTOOL\Apply-CRU-Profile.ps1" -Undo
echo Done. If the picture did not change yet, reboot.
pause
