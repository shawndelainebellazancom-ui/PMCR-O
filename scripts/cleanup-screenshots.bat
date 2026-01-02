@echo off
setlocal enabledelayedexpansion
echo ===========================================
echo 🧹 PMCR-O SCREENSHOT CLEANUP
echo ===========================================
echo.

cd /d "%~dp0.."

set LOGS_DIR=ProjectName.Recorder\cognitive_trail_logs

if exist "%LOGS_DIR%" goto :has_logs
echo 📁 No screenshots folder found (this is normal)
mkdir "%LOGS_DIR%" 2>nul
echo ✅ Created empty screenshots folder
goto :end_cleanup

:has_logs
echo 📁 Found screenshots folder: %LOGS_DIR%
echo.

REM Count files before cleanup
dir /b "%LOGS_DIR%\*.png" 2>nul | find /c ".png" > temp_count.txt
set /p count=<temp_count.txt
del temp_count.txt 2>nul

echo 📊 Current screenshots: !count!

if !count! GTR 0 goto :confirm_delete
echo ℹ️ No screenshots to clean up.
goto :end_cleanup

:confirm_delete
echo.
echo ⚠️ This will delete ALL screenshots in the cognitive_trail_logs folder
echo.
set /p confirm="Are you sure? (type 'yes' to confirm): "

if /i "!confirm!"=="yes" goto :do_delete
echo ❌ Cleanup cancelled.
goto :end_cleanup

:do_delete
echo 🗑️ Deleting screenshots...
rmdir /s /q "%LOGS_DIR%" 2>nul
mkdir "%LOGS_DIR%" 2>nul
echo ✅ Cleanup complete! Folder is now empty.
goto :end_cleanup

:end_cleanup

echo.
echo ===========================================
pause
