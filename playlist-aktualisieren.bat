@echo off
chcp 65001 >nul
echo Fireside Music Player - Playlist aktualisieren
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\playlist-aktualisieren.ps1"
echo.
pause
