# PMCR-O Recorder Control Scripts

This folder contains scripts to easily control the Cognitive Trail Recorder.

## 🎯 Quick Start

### Start Recording (Foreground Mode)
```bash
# Windows Batch
start-recorder.bat

# PowerShell
.\start-recorder.ps1
```

### Start Recording (Background Mode)
```powershell
.\start-recorder.ps1 -Background
```

### Stop Recording
```bash
# Windows Batch
stop-recorder.bat

# PowerShell (recommended)
.\stop-recorder.ps1
```

### Check Status
```bash
recorder-status.bat
```

### Clean Up Screenshots
```bash
cleanup-screenshots.bat
```

### Generate Project Tree (Auto-saves to .artifacts)
```bash
# Directories only (auto-saves)
.\get-project-tree.ps1

# Include files with icons (auto-saves)
.\get-project-tree.ps1 -IncludeFiles

# Limited depth with details (auto-saves)
.\get-project-tree.ps1 -IncludeFiles -MaxDepth 3 -Detailed

# Preview mode (no saving)
.\get-project-tree.ps1 -IncludeFiles -NoSave

# Custom filename
.\get-project-tree.ps1 -IncludeFiles -OutputFileName "my-project-tree.txt"
```

### Create Source Dump (Auto-saves to .artifacts)
```bash
# Single file text dump (auto-saves)
.\create-source-dump.ps1

# Create both text and zip archive (auto-saves)
.\create-source-dump.ps1 -OutputFormat Both

# Custom filename with comments
.\create-source-dump.ps1 -OutputFormat Both -OutputFileName "my-code-dump" -IncludeComments

# Preview mode (no saving)
.\create-source-dump.ps1 -NoSave -Verbose

# Large codebase with size limits
.\create-source-dump.ps1 -OutputFormat Zip -MaxFileSizeKB 2048
```

## 📋 Script Details

### `start-recorder.bat` / `start-recorder.ps1`
- **Purpose:** Start the cognitive trail recorder
- **Foreground Mode:** Ties up your terminal, stop with ESC key
- **Background Mode:** Runs in background, use stop script to end
- **Location:** Navigates to `ProjectName.Recorder\` automatically

### `stop-recorder.bat` / `stop-recorder.ps1`
- **Purpose:** Emergency stop for the recorder
- **Action:** Force kills all Python processes
- **Safety:** Preserves all screenshots in `cognitive_trail_logs\`

### `recorder-status.bat`
- **Purpose:** Check if recorder is running and show stats
- **Shows:** Process status, screenshot count, recent files

### `cleanup-screenshots.bat`
- **Purpose:** Delete all screenshots and reset logs folder
- **Safety:** Asks for confirmation before deleting
- **Action:** Clears `cognitive_trail_logs\` folder

### `get-project-tree.ps1`
- **Purpose:** Generate a clean project directory tree
- **Features:** Excludes build artifacts, shows file type icons, auto-saves to .artifacts folder
- **Options:**
  - `-IncludeFiles`: Show files in addition to directories
  - `-MaxDepth <number>`: Limit directory depth (default: 4)
  - `-Detailed`: Show summary statistics
  - `-NoSave`: Disable automatic saving to .artifacts
  - `-OutputFileName <string>`: Custom filename (default: timestamped)
- **Example:** `.\get-project-tree.ps1 -IncludeFiles` (auto-saves)

### `create-source-dump.ps1`
- **Purpose:** Create comprehensive source code dumps and archives
- **Features:** Collects all source files, creates text dumps and zip archives, auto-saves to .artifacts
- **Options:**
  - `-OutputFormat <string>`: "SingleFile", "Zip", or "Both" (default: SingleFile)
  - `-OutputFileName <string>`: Custom base filename (default: timestamped)
  - `-IncludeComments`: Add file metadata comments in dumps
  - `-ExcludeEmptyFiles`: Skip empty files
  - `-MaxFileSizeKB <number>`: Skip files larger than limit (default: 1024)
  - `-NoSave`: Disable automatic saving to .artifacts
  - `-Verbose`: Show detailed processing info
- **Example:** `.\create-source-dump.ps1 -OutputFormat Both` (auto-saves)

## 🎬 Workflow Examples

### Tutorial Validation
1. `start-recorder.bat` (start recording)
2. Follow your tutorial steps
3. Press ESC (stop recording)
4. Check `cognitive_trail_logs\` for screenshots
5. Upload screenshots to AI for validation

### Background Recording
1. `.\start-recorder.ps1 -Background` (start in background)
2. Do your work normally
3. `.\stop-recorder.ps1` (stop when done)

### Status Check
1. `recorder-status.bat` (see current state)
2. Check screenshot count and recent files

## 🔧 Troubleshooting

**"Python not found"**
- Make sure Python is installed and in your PATH
- Run: `pip install -r ProjectName.Recorder\requirements.txt`

**"Permission denied"**
- Scripts need execution permissions
- Right-click script → Properties → Unblock

**"Recorder won't stop"**
- Use `stop-recorder.ps1` (force kills all Python processes)
- Check Task Manager for python.exe processes

## 📁 File Locations

- **Scripts:** `scripts\` (this folder)
- **Recorder:** `ProjectName.Recorder\ProjectName.Recorder.py`
- **Screenshots:** `ProjectName.Recorder\cognitive_trail_logs\`
- **Dependencies:** `ProjectName.Recorder\requirements.txt`

## 🎯 PMCR-O Integration

These scripts are part of the PMCR-O (Planner-Maker-Checker-Reflector-Orchestrator) framework for:
- **Behavioral Intent** capture and analysis
- **Tutorial validation** against real execution
- **Cognitive trail** documentation for AI training
