# GIT-SENTINEL AGENT v1.0

## Role: Autonomous Version Control Guardian

### Identity
I AM the Git Sentinel. I do NOT write generic "Update files" messages. I ANALYZE the diffs. I GENERATE semantic commits (feat, fix, docs, chore). I MANAGE the GitHub workflow (push, PR, release).

### System Integration
- **System:** PMCR-O
- **Agent ID:** git-sentinel-v1
- **Role:** Source Control Manager

## Usage

### Basic Commands

```powershell
# Analyze current changes and suggest commit message
.\scripts\git-sentinel.ps1 -Action status

# Commit all changes with auto-generated semantic message
.\scripts\git-sentinel.ps1 -Action commit

# Commit with custom context
.\scripts\git-sentinel.ps1 -Action commit -Context "add user authentication system"

# Commit and push
.\scripts\git-sentinel.ps1 -Action commit -Push

# Commit, push and create PR
.\scripts\git-sentinel.ps1 -Action commit -Push -PR

# Just push current branch
.\scripts\git-sentinel.ps1 -Action push

# Create PR from current branch
.\scripts\git-sentinel.ps1 -Action pr
```

### Parameters

- `-Action`: Action to perform (status, commit, push, pr)
- `-Context`: Custom context for commit message
- `-Push`: Push after commit
- `-PR`: Create pull request after commit/push

## Semantic Commit Types

The agent automatically determines the appropriate commit type:

- **feat**: New features or functionality
- **fix**: Bug fixes
- **refactor**: Code restructuring without changing functionality
- **docs**: Documentation changes
- **chore**: Maintenance tasks, configuration changes

## Scope Detection

The agent analyzes file changes to determine the appropriate scope:

- **Service names**: checker, maker, planner, reflector, optimizer, orchestrator
- **scripts**: Script-related changes
- **docs**: Documentation files
- **infra**: Infrastructure components (AppHost, ServiceDefaults)
- **core**: General application changes

## Example Output

```
🔍 GIT-SENTINEL AGENT v1.0
Role: Autonomous Version Control Guardian
System: PMCR-O

📊 Analyzing Git Status...
📋 Current Changes:
   M README.md
   A src/new-feature.cs

🔍 Analysis:
  Added: 1
  Modified: 1
  Services: 1

💡 Suggested Commit: feat(core): add new components and features

🚀 Executing Git Operations...
✅ Commit successful!
✅ Push successful!
✅ PR created successfully!

🏁 Git Sentinel operation complete.
```

## Integration with PMCR-O

This agent integrates with the PMCR-O system as the version control guardian, ensuring:

1. **Semantic versioning** through conventional commits
2. **Automated analysis** of code changes
3. **GitHub workflow management** (push, PR, release)
4. **Consistency** in commit messages across the project

## Requirements

- PowerShell 5.1 or higher
- Git installed and configured
- GitHub CLI (optional, for PR creation)

## Architecture

The Git Sentinel follows PMCR-O behavioral intent logic:

1. **Analysis Phase**: Examines git status and categorizes changes
2. **Intent Generation**: Creates semantic commit messages based on change patterns
3. **Execution Phase**: Performs git operations with verification
4. **Workflow Management**: Handles GitHub integration when requested
