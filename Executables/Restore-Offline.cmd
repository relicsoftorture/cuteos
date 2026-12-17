@echo off
rem ==========================================================================================
rem  CuteOS offline service rollback - for when Windows no longer boots.
rem  Run it from the recovery command prompt (see README.txt next to this file).
rem  Loads the offline SYSTEM hive, imports Original\services-offline.reg (written before CuteOS
rem  changed anything), unloads the hive. Only service/driver start types are changed.
rem ==========================================================================================
setlocal
set "BK=%~dp0"
set "WIN=%~d0"
set "REGF=%BK%Original\services-offline.reg"

if not exist "%WIN%\Windows\System32\config\SYSTEM" (
    echo [FAILED] %WIN%\Windows\System32\config\SYSTEM not found. Run this from the Windows drive.
    exit /b 1
)
if not exist "%REGF%" (
    echo [FAILED] %REGF% not found.
    exit /b 1
)
echo Loading the offline SYSTEM hive from %WIN% ...
reg load HKLM\CUTEOS_OFFLINE "%WIN%\Windows\System32\config\SYSTEM"
if errorlevel 1 (
    echo [FAILED] Could not load the SYSTEM hive. If Windows is running, double-click Original\services.reg instead.
    exit /b 1
)
reg import "%REGF%"
set "RC=%errorlevel%"
reg unload HKLM\CUTEOS_OFFLINE
if not "%RC%"=="0" (
    echo [FAILED] reg import returned %RC%.
    exit /b %RC%
)
echo [OK] Service start types restored. Close this window and choose Continue.
exit /b 0
