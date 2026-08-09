@echo off
setlocal
set "SCRIPT=%~dp0run-windows.ps1"
powershell -NoProfile -NoLogo -Command ^
  "Write-Host 'Starting GRC Simple Trial (Windows launcher)...'"
if not exist "%SCRIPT%" (
  echo Missing launcher file: %SCRIPT%
  pause
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -NoLogo -File "%SCRIPT%" %*
set "RC=%ERRORLEVEL%"
if %RC% EQU 0 (
  echo.
  echo Launcher completed successfully.
) else (
  echo.
  echo Launcher failed with exit code %RC%.
)
pause
exit /b %RC%
