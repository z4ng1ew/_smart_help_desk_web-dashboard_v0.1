# tree.ps1 — Final Version ✅

# Load ignore patterns from .treeignore
$ignorePatterns = Get-Content .treeignore -ErrorAction SilentlyContinue | Where-Object { $_ -notmatch "^\s*#" -and $_ -notmatch "^\s*$" }

# Fallback if .treeignore is missing or empty
if (-not $ignorePatterns) {
    $ignorePatterns = @(
        "node_modules",
        ".git",
        "dist",
        "build",
        ".next",
        ".cache",
        "coverage",
        "*.log",
        "*.tmp",
        "*.map",
        ".DS_Store",
        "package-lock.json",
        "*.lock",
        "*.bak",
        "temp/",
        "tmp/"
    )
}

# Get root directory
$root = Get-Location

# Header
Write-Host "Project Tree (ignoring configured patterns):" -ForegroundColor Green
Write-Host ("=" * 60)

# Process all items recursively
Get-ChildItem -Recurse -Force | ForEach-Object {
    # Calculate relative path
    $relativePath = $_.FullName.Substring($root.Path.Length + 1).Replace('\', '/')

    # Check if item should be skipped
    $skip = $false
    foreach ($pattern in $ignorePatterns) {
        if ($relativePath -like "*$pattern*") {
            $skip = $true
            break
        }
    }
    if ($skip) { return }

    # Calculate depth — корневые элементы = 0, вложенные = +1 за каждый уровень
    if ($relativePath -match '[\\/]')
    {
        $parts = $relativePath -split '[\\/]' | Where-Object { $_ }
        $depth = $parts.Count - 1
    }
    else
    {
        $depth = 0
    }
    $indent = "  " * $depth

    # Output with indentation
    if ($_.PSIsContainer) {
        Write-Host "${indent}+ $($_.Name)/" -ForegroundColor Cyan
    } else {
        Write-Host "${indent}- $($_.Name)" -ForegroundColor White
    }
}