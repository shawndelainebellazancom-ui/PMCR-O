@echo off
echo ===========================================
echo 🛑 PMCR-O RECORDER EMERGENCY STOP
echo ===========================================
echo.

echo 🔍 Looking for running Python processes...
taskkill /F /IM python.exe /T >nul 2>&1

if %ERRORLEVEL% EQU 0 (
    echo ✅ Successfully stopped Python processes
    echo 🛑 Cognitive Trail Recorder has been stopped
) else (
    echo ℹ️ No Python processes found - recorder may already be stopped
)

echo.
echo 📁 Your screenshots are safe in: ProjectName.Recorder\cognitive_trail_logs\
echo ===========================================
pause
