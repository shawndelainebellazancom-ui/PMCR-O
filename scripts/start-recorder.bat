@echo off
echo ===========================================
echo 🔴 PMCR-O COGNITIVE TRAIL RECORDER
echo ===========================================
echo.

cd /d "%~dp0.."
cd ProjectName.Recorder

echo 📂 Working Directory: %CD%
echo 📸 Starting Cognitive Trail Capture...
echo.
echo Controls:
echo   - Every mouse click = screenshot
echo   - Every ENTER key = screenshot
echo   - Press ESC to stop recording
echo.
echo ===========================================

python ProjectName.Recorder.py

echo.
echo ===========================================
echo 🛑 Recording stopped.
echo 📁 Check cognitive_trail_logs folder for screenshots
echo ===========================================
pause
