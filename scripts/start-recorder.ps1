# PMCR-O Cognitive Trail Recorder - PowerShell Start Script
# Run with: .\start-recorder.ps1

param(
    [switch]$Background
)

Write-Host "==========================================="
Write-Host "🔴 PMCR-O COGNITIVE TRAIL RECORDER"
Write-Host "==========================================="
Write-Host ""

# Set working directory to recorder folder
$ScriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$ProjectRoot = Split-Path -Parent $ScriptPath
$RecorderDir = Join-Path $ProjectRoot "ProjectName.Recorder"

Set-Location $RecorderDir

Write-Host "📂 Working Directory: $PWD"
Write-Host "📸 Starting Cognitive Trail Capture..."
Write-Host ""
Write-Host "Controls:"
Write-Host "  - Every mouse click = screenshot"
Write-Host "  - Every ENTER key = screenshot"
Write-Host "  - Press ESC to stop recording"
Write-Host ""
Write-Host "==========================================="

if ($Background) {
    Write-Host "🚀 Starting in background mode..."
    $process = Start-Process python -ArgumentList "ProjectName.Recorder.py" -NoNewWindow -PassThru
    Write-Host "✅ Recorder started in background (PID: $($process.Id))"
    Write-Host "💡 Use stop-recorder.ps1 to stop it"
} else {
    Write-Host "🎯 Starting in foreground mode..."
    & python ProjectName.Recorder.py
}

Write-Host ""
Write-Host "==========================================="
Write-Host "🛑 Recording stopped."
Write-Host "📁 Check cognitive_trail_logs folder for screenshots"
Write-Host "==========================================="
Read-Host "Press Enter to exit"
