@echo off
set "PATH=%PATH%;%USERPROFILE%\.rokit\bin"
cd /d "%~dp0"
echo Starting Rojo server for Delvers. Keep this window open. Press Ctrl+C to stop.
rojo serve
pause
