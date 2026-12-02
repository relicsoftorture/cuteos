@echo off
rem ============================================================================
rem  PUPPYOS-IMOD.bat
rem  Disables xHCI interrupt moderation (IMOD = 0 on every interrupter of every
rem  USB controller) with xHCIImodDisable.exe in C:\Windows\IMOD, run with -silent.
rem  The tool uses the WinRing0 and InpOutX64 drivers next to it; both need the
rem  Microsoft vulnerable driver blocklist OFF (PUPPYOS sets that).
rem
rem  Runs at every logon from the all-users Startup folder: IMOD is a hardware
rem  register that resets on every boot.
rem
rem  Logs: %ProgramData%\PUPPYOS\imod.log (this launcher)
rem        %LOCALAPPDATA%\xHCI IMOD\Log.txt  (the tool, per register)
rem ============================================================================
setlocal EnableExtensions
set "IMOD=C:\Windows\IMOD"
set "ROOT=%ProgramData%\PUPPYOS"
set "LOG=%ROOT%\imod.log"
if not exist "%ROOT%" mkdir "%ROOT%"

rem Not elevated (only possible if UAC is turned back on): relaunch as admin.
fltmc 1>"%TEMP%\puppy-imod.tmp" 2>&1
if errorlevel 1 (
    echo %date% %time% not elevated, relaunching>>"%LOG%"
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs -WindowStyle Hidden"
    exit /b 0
)

echo ===== %date% %time% =====>>"%LOG%"
if not exist "%IMOD%\xHCIImodDisable.exe" (
    echo xHCIImodDisable.exe not found in %IMOD%>>"%LOG%"
    goto :end
)
pushd "%IMOD%"
"%IMOD%\xHCIImodDisable.exe" -silent>>"%LOG%" 2>&1
echo xHCIImodDisable exit code %errorlevel%>>"%LOG%"
popd

:end
rem NVIDIA dynamic P-states off (see PUPPYOS-GPU.ps1)
if exist "%ROOT%\PUPPYOS-GPU.ps1" powershell -NoProfile -ExecutionPolicy Bypass -File "%ROOT%\PUPPYOS-GPU.ps1"

echo finished %date% %time%>>"%LOG%"
exit /b 0
