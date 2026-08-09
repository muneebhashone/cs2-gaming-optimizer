@echo off
rem =========================================================
rem  CS2 Gaming Zone Optimizer - Windows 11
rem  Run as Administrator (auto-requested below)
rem =========================================================
cd /d "%~dp0"

rem --- Elevate to Administrator if not already ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo ==============================================
echo  CS2 GAMING ZONE OPTIMIZER  (Windows 11)
echo ==============================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0optimize.ps1" -DisableVBS
echo.
echo Script finished. Press any key to close.
pause >nul
