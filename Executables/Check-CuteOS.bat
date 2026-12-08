@echo off
rem Shows which CuteOS components are active. Read-only - changes nothing. The result opens in Notepad.
if not exist "%ProgramData%\PUPPYOS\Check-CuteOS.ps1" (
  echo Check-CuteOS.ps1 is missing from %ProgramData%\PUPPYOS
  pause
  exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%ProgramData%\PUPPYOS\Check-CuteOS.ps1"
if errorlevel 1 pause
