@echo off
rem Re-imports the PUPPYOS NVIDIA profile (Opline values, CUDA - Force P2 State off, etc.).
rem Run once after every clean NVIDIA driver install - a clean install wipes driver profiles.
set "P=%ProgramData%\PUPPYOS"
if not exist "%P%\nvidiaProfileInspector.exe" (echo nvidiaProfileInspector.exe not found in %P% & pause & exit /b 1)
"%P%\nvidiaProfileInspector.exe" -silentImport "%P%\PUPPYOS-Base.nip"
echo Imported. Reboot or restart your games.
pause
