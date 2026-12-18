@echo off
title SaveYourWorld Backup Companion
cd /d "%~dp0"
where python >nul 2>nul
if %errorlevel%==0 (
    python saveyourworld_backup.py --max-backups 10
) else (
    py -3 saveyourworld_backup.py --max-backups 10
)
pause
