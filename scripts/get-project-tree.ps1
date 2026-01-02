# PMCR-O Project Tree Generator
# Creates a clean directory tree excluding build artifacts and temporary files

param(
    [string]$Path = "$PSScriptRoot\..",
    [int]$MaxDepth = 4,
    [switch]$IncludeFiles,
    [switch]$Detailed,
    [switch]$NoSave,  # Use this to disable automatic saving
    [string]$OutputFileName = "project-tree-$(Get-Date -Format 'yyyyMMdd-HHmmss').txt"
)

function Get-CleanProjectTree {
    param(
        [string]$RootPath,
        [string]$CurrentPath = "",
        [int]$CurrentDepth = 0,
        [int]$MaxDepth = 4,
        [bool]$IncludeFiles = $false
    )

    $outputLines = [System.Collections.Generic.List[string]]::new()

    # Define excluded directories and files
    $excludedDirs = @(
        'bin', 'obj', '.vs', '.vscode', '.git', '.github',
        '__pycache__', 'node_modules', '.nuget', 'packages',
        '.next', '.dist', 'build', 'dist', '.cache'
    )

    $excludedFiles = @(
        '*.user', '*.tmp', '*.temp', '*.log', '*.cache',
        '*.pdb', '*.exe', '*.dll', 'Thumbs.db', '.DS_Store',
        '*.suo', '*.cache', '*.lock', '*.bak'
    )

    # Get full path
    $fullPath = if ($CurrentPath) { Join-Path $RootPath $CurrentPath } else { $RootPath }

    # Check if we've exceeded max depth
    if ($CurrentDepth -gt $MaxDepth) { return $outputLines.ToArray() }

    # Get directory contents
    try {
        $items = Get-ChildItem -Path $fullPath -ErrorAction Stop
    }
    catch {
        return $outputLines.ToArray()
    }

    # Filter items
    $filteredItems = $items | Where-Object {
        if ($_.PSIsContainer) {
            # Exclude directories in our exclusion list
            $_.Name -notin $excludedDirs -and
            !$_.Name.StartsWith('.') -and
            $_.Name -notmatch '^temp|tmp|cache|log'
        }
        else {
            # Exclude files in our exclusion list
            $excludeFile = $false
            foreach ($pattern in $excludedFiles) {
                if ($_.Name -like $pattern) {
                    $excludeFile = $true
                    break
                }
            }
            !$excludeFile
        }
    }

    # Sort items (directories first, then files alphabetically)
    $sortedItems = $filteredItems | Sort-Object { $_.PSIsContainer -eq $false }, Name

    foreach ($item in $sortedItems) {
        # Create indentation
        $indent = "  " * $CurrentDepth
        $prefix = if ($CurrentDepth -eq 0) { "" } else { "├── " }

        if ($item.PSIsContainer) {
            $outputLines.Add("$indent$prefix📁 $($item.Name)/")

            # Recurse into subdirectories
            $subPath = if ($CurrentPath) { Join-Path $CurrentPath $item.Name } else { $item.Name }
            $subOutput = Get-CleanProjectTree -RootPath $RootPath -CurrentPath $subPath -CurrentDepth ($CurrentDepth + 1) -MaxDepth $MaxDepth -IncludeFiles $IncludeFiles
            foreach ($line in $subOutput) {
                $outputLines.Add($line)
            }
        }
        elseif ($IncludeFiles) {
            $fileIcon = switch ($item.Extension.ToLower()) {
                '.ps1' { '📜' }
                '.bat' { '📜' }
                '.cs' { '🔷' }
                '.py' { '🐍' }
                '.json' { '📋' }
                '.xml' { '📄' }
                '.md' { '📖' }
                '.yaml' { '📄' }
                '.yml' { '📄' }
                '.txt' { '📄' }
                '.html' { '🌐' }
                '.css' { '🎨' }
                '.js' { '📜' }
                '.slnx' { '🔧' }
                '.csproj' { '🔧' }
                '.pyproj' { '🐍' }
                default { '📄' }
            }
            $outputLines.Add("$indent$prefix$fileIcon $($item.Name)")
        }
    }

    return $outputLines.ToArray()
}

# Initialize output collection
$outputLines = [System.Collections.Generic.List[string]]::new()

# Main execution
$outputLines.Add("===========================================")
$outputLines.Add("🌳 PMCR-O PROJECT TREE")
$outputLines.Add("===========================================")
$outputLines.Add("📍 Scanning: $Path")
$outputLines.Add("📊 Max Depth: $MaxDepth")
if ($IncludeFiles) { $outputLines.Add("📄 Including Files: Yes") } else { $outputLines.Add("📁 Directories Only: Yes") }
$outputLines.Add("===========================================")
$outputLines.Add("")

# Show project root
$rootName = Split-Path $Path -Leaf
$outputLines.Add("📦 $rootName/")
$outputLines.Add("")

# Generate tree (capture output)
$treeOutput = Get-CleanProjectTree -RootPath $Path -MaxDepth $MaxDepth -IncludeFiles $IncludeFiles
if ($treeOutput -and $treeOutput.Count -gt 0) {
    foreach ($line in $treeOutput) {
        $outputLines.Add($line)
    }
}

$outputLines.Add("")
$outputLines.Add("===========================================")
$outputLines.Add("✅ Project tree generated successfully!")
$outputLines.Add("===========================================")

if ($Detailed) {
    $outputLines.Add("")
    $outputLines.Add("📊 Summary:")
    $totalDirs = (Get-ChildItem -Path $Path -Directory -Recurse | Where-Object {
        $excluded = @('bin', 'obj', '.vs', '.vscode', '.git', '__pycache__', 'node_modules', '.nuget', 'packages')
        $_.Name -notin $excluded -and !$_.Name.StartsWith('.')
    }).Count
    $outputLines.Add("   📁 Directories: $totalDirs")

    if ($IncludeFiles) {
        $totalFiles = (Get-ChildItem -Path $Path -File -Recurse | Where-Object {
            $excluded = @('*.user', '*.tmp', '*.temp', '*.log', '*.cache', '*.pdb', '*.exe', '*.dll', 'Thumbs.db', '.DS_Store', '*.suo')
            $excludeFile = $false
            foreach ($pattern in $excluded) {
                if ($_.Name -like $pattern) { $excludeFile = $true; break }
            }
            !$excludeFile
        }).Count
        $outputLines.Add("   📄 Files: $totalFiles")
    }
}

# Display output
foreach ($line in $outputLines) {
    Write-Host $line
}

# Automatically save to .artifacts unless -NoSave is specified
if (!$NoSave) {
    $artifactsPath = Join-Path $PSScriptRoot ".." ".artifacts"
    $outputFilePath = Join-Path $artifactsPath $OutputFileName

    # Ensure .artifacts directory exists
    if (!(Test-Path $artifactsPath)) {
        New-Item -ItemType Directory -Path $artifactsPath -Force | Out-Null
    }

    # Save output to file
    $outputLines | Out-File -FilePath $outputFilePath -Encoding UTF8

    Write-Host ""
    Write-Host "💾 Project tree saved to: $outputFilePath"
    Write-Host "==========================================="
}
