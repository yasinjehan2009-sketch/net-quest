@echo off
echo Installing Net Quest...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" -Source "%~dp0."
echo.
echo Done! Open "Net Quest" from your desktop.
pause
