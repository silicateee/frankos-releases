@echo off
rem Double-click to install FrankOS. See install.ps1 for what it does.
title FrankOS installer
if not exist "%~dp0install.ps1" goto extract
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1"
goto end
:extract
echo Extract the whole ZIP file first, then run Install-FrankOS.cmd from the extracted folder.
:end
echo.
pause
