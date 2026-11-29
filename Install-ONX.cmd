@echo off
setlocal
cd /d "%~dp0"

where pwsh.exe >nul 2>&1
if not errorlevel 1 (
    set "ONX_POWERSHELL=pwsh.exe"
) else (
    set "ONX_POWERSHELL=powershell.exe"
)

"%ONX_POWERSHELL%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\install.ps1" %*
set "ONX_EXIT_CODE=%ERRORLEVEL%"

echo.
if "%ONX_EXIT_CODE%"=="0" (
    echo Installation finished. Use the ONX Frost Glass shortcut on your desktop.
) else (
    echo Installation failed with exit code %ONX_EXIT_CODE%.
)
pause
exit /b %ONX_EXIT_CODE%
