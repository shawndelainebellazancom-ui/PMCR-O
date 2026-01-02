# PMCR-O Recorder Emergency Stop Script
# Run with: .\stop-recorder.ps1

Write-Host "==========================================="
Write-Host "🛑 PMCR-O RECORDER EMERGENCY STOP"
Write-Host "==========================================="
Write-Host ""

Write-Host "🔍 Looking for running Python processes..."

$pythonProcesses = Get-Process python -ErrorAction SilentlyContinue

if ($pythonProcesses) {
    Write-Host "✅ Found $($pythonProcesses.Count) Python process(es):"
    foreach ($process in $pythonProcesses) {
        Write-Host "   - PID: $($process.Id) - Started: $($process.StartTime)"
    }

    Write-Host "🛑 Stopping all Python processes..."
    $pythonProcesses | Stop-Process -Force

    Write-Host "✅ Successfully stopped all Python processes"
    Write-Host "🛑 Cognitive Trail Recorder has been stopped"
} else {
    Write-Host "ℹ️ No Python processes found - recorder may already be stopped"
}

Write-Host ""
Write-Host "📁 Your screenshots are safe in: ProjectName.Recorder\cognitive_trail_logs\"
Write-Host "==========================================="

# Only prompt for input if running interactively
if ($Host.UI.RawUI.KeyAvailable -or $PSVersionTable.PSVersion.Major -lt 7) {
    Read-Host "Press Enter to exit"
}
