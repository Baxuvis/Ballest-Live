@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0refresh_workshop_list.ps1"
echo.
pause
