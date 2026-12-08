@echo off
rem Shows which CuteOS components are active. Read-only - changes nothing. The result opens in Notepad.
if not exist "%ProgramData%\CuteOS\Check-CuteOS.ps1" (
  echo Check-CuteOS.ps1 is missing from %ProgramData%\CuteOS
  pause
  exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%ProgramData%\CuteOS\Check-CuteOS.ps1"
if errorlevel 1 pause
