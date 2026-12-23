@echo off
set "KOSETUP_DIR=%~1"
start "" "%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0setup\KoSetup.ps1" -Focus restore -Game 0
