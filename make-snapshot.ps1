# Create build/code_snapshot.txt from real files on disk
# Order: default.project.json, rokit.toml, then all Scripts/** files sorted by path

$projectRoot = $PSScriptRoot
$outputFile = Join-Path $projectRoot "build\code_snapshot.txt"
$encoding = [System.Text.Encoding]::UTF8

# Collect all files in order
$filesToProcess = @()
$totalSize = 0
$fileCount = 0

# 1. default.project.json
$path1 = Join-Path $projectRoot "default.project.json"
if (Test-Path $path1) {
    $size1 = (Get-Item $path1).Length
    $filesToProcess += @{ RelativePath = "default.project.json"; FullPath = $path1; Size = $size1 }
    $totalSize += $size1
    $fileCount += 1
    Write-Host "default.project.json`t$size1 bytes"
}

# 2. rokit.toml
$path2 = Join-Path $projectRoot "rokit.toml"
if (Test-Path $path2) {
    $size2 = (Get-Item $path2).Length
    $filesToProcess += @{ RelativePath = "rokit.toml"; FullPath = $path2; Size = $size2 }
    $totalSize += $size2
    $fileCount += 1
    Write-Host "rokit.toml`t$size2 bytes"
}

# 3. All files under Scripts/ (sorted by path)
$scriptsDir = Join-Path $projectRoot "Scripts"
if (Test-Path $scriptsDir) {
    $allFiles = Get-ChildItem -Path $scriptsDir -File -Recurse | Sort-Object FullName
    foreach ($file in $allFiles) {
        $relativePath = "Scripts\" + $file.FullName.Substring($scriptsDir.Length + 1)
        $size = $file.Length
        $filesToProcess += @{ RelativePath = $relativePath; FullPath = $file.FullName; Size = $size }
        $totalSize += $size
        $fileCount += 1
        Write-Host "$relativePath`t$size bytes"
    }
}

# Write snapshot file
$outputContent = ""
foreach ($fileInfo in $filesToProcess) {
    $outputContent += "===== $($fileInfo.RelativePath) =====`n"
    $fileContent = Get-Content -Path $fileInfo.FullPath -Raw
    $outputContent += $fileContent
    if (-not $fileContent.EndsWith("`n")) {
        $outputContent += "`n"
    }
    $outputContent += "`n"
}

# Write with UTF-8 without BOM
[System.IO.File]::WriteAllText($outputFile, $outputContent, $encoding)

Write-Host ""
Write-Host "Total size: $totalSize bytes"
Write-Host "Total files: $fileCount"
Write-Host "Written to: $outputFile"
