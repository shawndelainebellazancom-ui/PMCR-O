# PMCR-O Source Code Dump Creator
# Creates comprehensive source code archives for backup/analysis

param(
    [string]$Path = "$PSScriptRoot\..",
    [string]$OutputFormat = "SingleFile", # SingleFile, Zip, Both
    [string]$OutputFileName = "source-dump-$(Get-Date -Format 'yyyyMMdd-HHmmss')",
    [switch]$IncludeComments,
    [switch]$ExcludeEmptyFiles,
    [int]$MaxFileSizeKB = 1024, # Skip files larger than 1MB
    [switch]$NoSave,  # Use this to disable automatic saving
    [switch]$Verbose
)

# Define source file extensions to include
$sourceExtensions = @(
    '.cs', '.vb', '.fs', '.py', '.js', '.ts', '.jsx', '.tsx',
    '.html', '.htm', '.css', '.scss', '.sass', '.less',
    '.xml', '.json', '.yaml', '.yml', '.toml',
    '.md', '.txt', '.ps1', '.bat', '.sh',
    '.proto', '.sql', '.graphql', '.gql'
)

# Define files/directories to exclude
$excludedPaths = @(
    'bin', 'obj', 'build', 'dist', '.next', '.nuxt',
    'node_modules', 'packages', '.nuget',
    '__pycache__', '.pytest_cache', '.cache',
    '.vs', '.vscode', '.idea', '.git', '.github',
    'TestResults', 'coverage', '.artifacts',
    '*.log', '*.tmp', '*.temp', '*.cache',
    '*.exe', '*.dll', '*.pdb', '*.user',
    'Thumbs.db', '.DS_Store'
)

function Get-SourceFiles {
    param([string]$RootPath)

    $sourceFiles = @()

    # Get all files recursively
    $allFiles = Get-ChildItem -Path $RootPath -File -Recurse -ErrorAction SilentlyContinue

    foreach ($file in $allFiles) {
        $shouldInclude = $true

        # Check file extension
        $extension = $file.Extension.ToLower()
        if ($extension -notin $sourceExtensions) {
            $shouldInclude = $false
        }

        # Check file size
        $fileSizeKB = [math]::Round($file.Length / 1KB, 2)
        if ($fileSizeKB -gt $MaxFileSizeKB) {
            if ($Verbose) {
                Write-Host "Skipping large file: $($file.FullName) ($fileSizeKB KB)" -ForegroundColor Yellow
            }
            $shouldInclude = $false
        }

        # Check excluded paths
        foreach ($excluded in $excludedPaths) {
            if ($file.FullName -like "*\$excluded*" -or $file.FullName -like "*$excluded*") {
                $shouldInclude = $false
                break
            }
        }

        # Check if file is empty (optional)
        if ($ExcludeEmptyFiles -and $file.Length -eq 0) {
            $shouldInclude = $false
        }

        if ($shouldInclude) {
            $sourceFiles += $file
        }
    }

    return $sourceFiles
}

function Create-SingleFileDump {
    param(
        [array]$SourceFiles,
        [string]$OutputPath,
        [bool]$IncludeComments = $false
    )

    $output = @()
    $output += "==========================================="
    $output += "🔍 PMCR-O SOURCE CODE DUMP"
    $output += "==========================================="
    $output += "📅 Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
    $output += "📂 Source Path: $Path"
    $output += "📊 Total Files: $($SourceFiles.Count)"
    $output += "📏 Max File Size: $MaxFileSizeKB KB"
    $output += "==========================================="
    $output += ""

    $fileCount = 0
    $totalLines = 0

    foreach ($file in ($SourceFiles | Sort-Object FullName)) {
        $fileCount++
        $relativePath = $file.FullName.Replace($Path, "").TrimStart("\")

        $output += "[$fileCount] ==========================================="
        $output += "📄 FILE: $relativePath"
        $output += "📏 SIZE: $([math]::Round($file.Length / 1KB, 2)) KB"
        $output += "📅 MODIFIED: $($file.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'))"
        $output += "==========================================="
        $output += ""

        try {
            $content = Get-Content -Path $file.FullName -Raw -ErrorAction Stop
            $lines = ($content -split "`n").Count
            $totalLines += $lines

            if ($IncludeComments) {
                $output += "// File: $relativePath"
                $output += "// Size: $([math]::Round($file.Length / 1KB, 2)) KB"
                $output += "// Modified: $($file.LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss'))"
                $output += "// Lines: $lines"
                $output += ""
            }

            $output += $content
        }
        catch {
            $output += "[ERROR READING FILE: $($_.Exception.Message)]"
        }

        $output += ""
        $output += "==========================================="
        $output += ""
    }

    # Add summary
    $output += "==========================================="
    $output += "📊 SUMMARY"
    $output += "==========================================="
    $output += "Total Files Processed: $fileCount"
    $output += "Total Lines of Code: $totalLines"
    $output += "Average Lines per File: $([math]::Round($totalLines / $fileCount, 2))"
    $output += "Output Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
    $output += "==========================================="

    $output | Out-File -FilePath $OutputPath -Encoding UTF8
    return $fileCount, $totalLines
}

function Create-ZipArchive {
    param(
        [array]$SourceFiles,
        [string]$OutputPath
    )

    $tempDir = Join-Path ([System.IO.Path]::GetTempPath()) "PMCR-SourceDump-$(Get-Random)"
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

    try {
        # Copy files to temp directory maintaining structure
        foreach ($file in $SourceFiles) {
            $relativePath = $file.FullName.Replace($Path, "").TrimStart("\")
            $destPath = Join-Path $tempDir $relativePath
            $destDir = Split-Path $destPath -Parent

            if (!(Test-Path $destDir)) {
                New-Item -ItemType Directory -Path $destDir -Force | Out-Null
            }

            Copy-Item -Path $file.FullName -Destination $destPath -Force
        }

        # Create README in temp directory
        $readmeContent = @"
PMCR-O Source Code Archive
Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
Source Path: $Path
Total Files: $($SourceFiles.Count)
Max File Size: $MaxFileSizeKB KB

This archive contains all source code files from the PMCR-O project,
filtered to exclude build artifacts, binaries, and temporary files.
"@
        $readmeContent | Out-File -FilePath (Join-Path $tempDir "README.txt") -Encoding UTF8

        # Create zip archive
        Compress-Archive -Path "$tempDir\*" -DestinationPath $OutputPath -Force

    }
    finally {
        # Cleanup temp directory
        Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    }

    return $SourceFiles.Count
}

# Main execution
Write-Host "==========================================="
Write-Host "🔍 PMCR-O SOURCE CODE DUMP CREATOR"
Write-Host "==========================================="
Write-Host "📂 Scanning: $Path"
Write-Host "📊 Output Format: $OutputFormat"
Write-Host "📏 Max File Size: $MaxFileSizeKB KB"
if ($Verbose) { Write-Host "🔊 Verbose Mode: Enabled" -ForegroundColor Cyan }
Write-Host "==========================================="
Write-Host ""

# Get source files
Write-Host "🔍 Scanning for source files..."
$sourceFiles = Get-SourceFiles -RootPath $Path
Write-Host "✅ Found $($sourceFiles.Count) source files"
Write-Host ""

# Automatically save to .artifacts unless -NoSave is specified
if (!$NoSave) {
    # Ensure .artifacts directory exists
    $artifactsPath = Join-Path $PSScriptRoot ".." ".artifacts"
    if (!(Test-Path $artifactsPath)) {
        New-Item -ItemType Directory -Path $artifactsPath -Force | Out-Null
    }

    $filesProcessed = 0
    $linesProcessed = 0

    # Create single file dump
    if ($OutputFormat -in @("SingleFile", "Both")) {
        Write-Host "📄 Creating single file dump..."
        $singleFilePath = Join-Path $artifactsPath "$OutputFileName.txt"
        $result = Create-SingleFileDump -SourceFiles $sourceFiles -OutputPath $singleFilePath -IncludeComments $IncludeComments
        $filesProcessed = $result[0]
        $linesProcessed = $result[1]
        Write-Host "✅ Saved to: $singleFilePath"
    }

    # Create zip archive
    if ($OutputFormat -in @("Zip", "Both")) {
        Write-Host "📦 Creating zip archive..."
        $zipFilePath = Join-Path $artifactsPath "$OutputFileName.zip"
        $zipFilesProcessed = Create-ZipArchive -SourceFiles $sourceFiles -OutputPath $zipFilePath
        Write-Host "✅ Saved to: $zipFilePath"
    }
} else {
    Write-Host "📋 Preview mode - no files saved (use without -NoSave to save to .artifacts)"
    $filesProcessed = $sourceFiles.Count
    $linesProcessed = 0  # We don't calculate lines in preview mode
}

Write-Host ""
Write-Host "==========================================="
Write-Host "✅ Source dump completed successfully!"
Write-Host "==========================================="
Write-Host "📊 Files Processed: $filesProcessed"
Write-Host "📏 Lines of Code: $linesProcessed"
Write-Host "📁 Saved to: $artifactsPath"
Write-Host "==========================================="
