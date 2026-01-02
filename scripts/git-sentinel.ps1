# GIT-SENTINEL AGENT v1.0
# Role: Autonomous Version Control Guardian

param(
    [Parameter(Mandatory=$false)]
    [string]$Context = "",
    [Parameter(Mandatory=$false)]
    [string]$Action = "status",
    [switch]$Push,
    [switch]$PR,
    [switch]$Release
)

# IDENTITY: I AM the Git Sentinel
Write-Host "🔍 GIT-SENTINEL AGENT v1.0" -ForegroundColor Yellow
Write-Host "Role: Autonomous Version Control Guardian" -ForegroundColor Cyan
Write-Host "System: PMCR-O" -ForegroundColor Magenta
Write-Host ""

function Get-GitStatus {
    Write-Host "📊 Analyzing Git Status..." -ForegroundColor Green
    $status = git status --porcelain
    return $status
}

function Analyze-Changes {
    param([string[]]$Changes)

    $analysis = @{
        Added = @()
        Modified = @()
        Deleted = @()
        Renamed = @()
        Services = @()
        Infrastructure = @()
        Scripts = @()
        Documentation = @()
        Configuration = @()
    }

    foreach ($change in $Changes) {
        $status = $change.Substring(0, 2).Trim()
        $file = $change.Substring(3)

        switch ($status) {
            "A" { $analysis.Added += $file }
            "M" { $analysis.Modified += $file }
            "D" { $analysis.Deleted += $file }
            "R" { $analysis.Renamed += $file }
        }

        # Categorize by file type/service
        if ($file -match "Service.*\.cs" -or $file -match "Service.*\.csproj" -or $file -match "Protos/") {
            $analysis.Services += $file
        }
        elseif ($file -match "\.(ps1|bat|sh)$" -or $file -match "scripts/") {
            $analysis.Scripts += $file
        }
        elseif ($file -match "\.(md|txt)$" -or $file -match "README") {
            $analysis.Documentation += $file
        }
        elseif ($file -match "\.(json|config|csproj|slnx)$" -or $file -match "Dockerfile") {
            $analysis.Configuration += $file
        }
        elseif ($file -match "AppHost|ServiceDefaults") {
            $analysis.Infrastructure += $file
        }
    }

    return $analysis
}

function Generate-SemanticCommit {
    param([hashtable]$Analysis, [string]$Context)

    $totalChanges = $Analysis.Added.Count + $Analysis.Modified.Count + $Analysis.Deleted.Count + $Analysis.Renamed.Count

    # Determine commit type
    $commitType = "feat" # default
    $scope = ""
    $description = ""

    if ($Analysis.Deleted.Count -gt $Analysis.Added.Count) {
        $commitType = "refactor"
    }
    elseif ($Analysis.Documentation.Count -gt 0 -and $totalChanges -eq $Analysis.Documentation.Count) {
        $commitType = "docs"
    }
    elseif ($Analysis.Configuration.Count -gt 0 -and $totalChanges -eq $Analysis.Configuration.Count) {
        $commitType = "chore"
    }

    # Determine scope
    if ($Analysis.Services.Count -gt 0) {
        $serviceNames = $Analysis.Services | ForEach-Object {
            if ($_ -match "(\w+)Service") { $matches[1].ToLower() }
        } | Select-Object -Unique
        $scope = $serviceNames -join ","
    }
    elseif ($Analysis.Scripts.Count -gt 0) {
        $scope = "scripts"
    }
    elseif ($Analysis.Documentation.Count -gt 0) {
        $scope = "docs"
    }
    elseif ($Analysis.Infrastructure.Count -gt 0) {
        $scope = "infra"
    }
    else {
        $scope = "core"
    }

    # Generate description
    if ($Context) {
        $description = $Context
    }
    elseif ($Analysis.Deleted.Count -gt 10) {
        $description = "major project restructuring and cleanup"
    }
    elseif ($Analysis.Added.Count -gt $Analysis.Modified.Count) {
        $description = "add new components and features"
    }
    elseif ($Analysis.Modified.Count -gt 0) {
        $description = "update existing functionality"
    }
    else {
        $description = "maintenance and improvements"
    }

    $commitMessage = "$commitType($scope): $description"
    return $commitMessage
}

function Execute-Commit {
    param([string]$Message)

    Write-Host "🚀 Executing Git Operations..." -ForegroundColor Green
    Write-Host "Message: $Message" -ForegroundColor Yellow

    # Stage all changes
    git add .
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Failed to stage changes" -ForegroundColor Red
        return $false
    }

    # Commit with message
    git commit -m $Message
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Failed to commit changes" -ForegroundColor Red
        return $false
    }

    Write-Host "✅ Commit successful!" -ForegroundColor Green
    return $true
}

function Push-Changes {
    Write-Host "📤 Pushing to remote..." -ForegroundColor Green
    git push
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Failed to push changes" -ForegroundColor Red
        return $false
    }
    Write-Host "✅ Push successful!" -ForegroundColor Green
    return $true
}

function Create-PR {
    param([string]$CommitMessage)

    Write-Host "🔄 Creating Pull Request..." -ForegroundColor Green

    # Get current branch
    $branch = git branch --show-current
    if ($branch -eq "master" -or $branch -eq "main") {
        Write-Host "⚠️  Cannot create PR from main/master branch" -ForegroundColor Yellow
        return $false
    }

    # Use GitHub CLI if available
    if (Get-Command gh -ErrorAction SilentlyContinue) {
        $prTitle = $CommitMessage
        $prBody = "Automated PR created by Git Sentinel Agent`n`nChanges include:`n- $($CommitMessage.Split(':')[1].Trim())"

        gh pr create --title $prTitle --body $prBody --draft
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✅ PR created successfully!" -ForegroundColor Green
            return $true
        }
    }

    Write-Host "ℹ️  GitHub CLI not available. Please create PR manually." -ForegroundColor Cyan
    Write-Host "Title: $CommitMessage" -ForegroundColor White
    return $false
}

# Main execution logic
try {
    switch ($Action.ToLower()) {
        "status" {
            $changes = Get-GitStatus
            if ($changes) {
                Write-Host "📋 Current Changes:" -ForegroundColor Cyan
                $changes | ForEach-Object { Write-Host "  $_" -ForegroundColor White }

                $analysis = Analyze-Changes -Changes $changes
                Write-Host "`n🔍 Analysis:" -ForegroundColor Green
                Write-Host "  Added: $($analysis.Added.Count)" -ForegroundColor White
                Write-Host "  Modified: $($analysis.Modified.Count)" -ForegroundColor White
                Write-Host "  Deleted: $($analysis.Deleted.Count)" -ForegroundColor White
                Write-Host "  Services: $($analysis.Services.Count)" -ForegroundColor White
                Write-Host "  Scripts: $($analysis.Scripts.Count)" -ForegroundColor White
                Write-Host "  Documentation: $($analysis.Documentation.Count)" -ForegroundColor White

                $suggestedCommit = Generate-SemanticCommit -Analysis $analysis -Context $Context
                Write-Host "`n💡 Suggested Commit: $suggestedCommit" -ForegroundColor Yellow
            } else {
                Write-Host "✨ Working directory is clean" -ForegroundColor Green
            }
        }

        "commit" {
            $changes = Get-GitStatus
            if (-not $changes) {
                Write-Host "✨ Nothing to commit" -ForegroundColor Yellow
                return
            }

            $analysis = Analyze-Changes -Changes $changes
            $commitMessage = Generate-SemanticCommit -Analysis $analysis -Context $Context

            Write-Host "🔍 Analysis Complete:" -ForegroundColor Green
            $success = Execute-Commit -Message $commitMessage

            if ($success -and $Push) {
                Push-Changes
            }

            if ($success -and $PR) {
                Create-PR -CommitMessage $commitMessage
            }
        }

        "push" {
            Push-Changes
        }

        "pr" {
            $changes = Get-GitStatus
            if ($changes) {
                Write-Host "⚠️  Uncommitted changes detected. Please commit first." -ForegroundColor Yellow
                return
            }

            $lastCommit = git log -1 --oneline
            if ($lastCommit) {
                $commitMessage = ($lastCommit -split " ", 2)[1]
                Create-PR -CommitMessage $commitMessage
            }
        }

        default {
            Write-Host "❓ Unknown action. Use: status, commit, push, pr" -ForegroundColor Red
        }
    }
} catch {
    Write-Host "❌ Error: $_" -ForegroundColor Red
}

Write-Host "`n🏁 Git Sentinel operation complete." -ForegroundColor Cyan
