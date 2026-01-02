@echo off
setlocal enabledelayedexpansion
echo ===========================================
echo 📊 PMCR-O RECORDER STATUS CHECK
echo ===========================================
echo.

cd /d "%~dp0.."

echo 🔍 Checking for running Python processes...
tasklist /FI "IMAGENAME eq python.exe" /NH >nul 2>&1

if %ERRORLEVEL% EQU 0 (
    echo ✅ Python process found - Recorder appears to be RUNNING
    for /f "tokens=2" %%i in ('tasklist /FI "IMAGENAME eq python.exe" /NH') do (
        echo    Process ID: %%i
    )
) else (
    echo 🛑 No Python processes found - Recorder appears to be STOPPED
)

echo.
echo 📁 Screenshot Status:
if exist "ProjectName.Recorder\cognitive_trail_logs" goto :has_logs
echo    No cognitive_trail_logs folder found
echo    (This is normal if recorder hasn't been started yet)
goto :end_status

:has_logs
echo    Folder exists: ProjectName.Recorder\cognitive_trail_logs
dir /b "ProjectName.Recorder\cognitive_trail_logs\*.png" 2>nul | find /c ".png" > temp_count.txt
set /p count=<temp_count.txt
del temp_count.txt 2>nul
echo    Screenshots captured: !count!
echo.
echo    All screenshots (newest first):
dir /b /o-d "ProjectName.Recorder\cognitive_trail_logs\*.png" 2>nul

:end_status

echo.
echo ===========================================
echo 🎮 Available Commands:
echo    start-recorder.bat  - Start recording
echo    stop-recorder.bat   - Emergency stop
echo    recorder-status.bat - Check status (this)
echo ===========================================
pause
