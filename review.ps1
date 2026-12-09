param(
	[Parameter(Mandatory = $true)]
	[string]$Message,
	[switch]$Push = $false
)

$ErrorActionPreference = "Continue"

# Step 1: Add rokit to PATH
$env:Path += ";$env:USERPROFILE\.rokit\bin"

$results = @{
	"SYNTAX"   = "PASS"
	"BOM"      = "PASS"
	"BUILD"    = "PASS"
	"SNAPSHOT" = "PASS"
	"SAFETY"   = "PASS"
	"COMMIT"   = "PASS"
	"PATCH"    = "PASS"
	"REPORT"   = "PASS"
	"PACK"     = "PASS"
	"PUSH"     = "PASS"
}

$details = @{
	syntaxErrors  = @()
	bomFiles      = @()
	commitHash    = ""
	stagedFiles   = @()
}

# Step 2: SYNTAX check
Write-Host "Step 2: SYNTAX check..."
$syntaxOutput = stylua --check Scripts 2>&1
$syntaxMatches = $syntaxOutput | Select-String -Pattern "error|could not|unexpected"
if ($syntaxMatches) {
	$results["SYNTAX"] = "FAIL"
	$details.syntaxErrors = $syntaxMatches | ForEach-Object { $_.Line }
	Write-Host "SYNTAX: FAIL - found errors"
}
else {
	Write-Host "SYNTAX: PASS"
}

# Step 3: TYPES check
Write-Host "Step 3: TYPES check..."
$typesOutput = .\check-types.ps1 2>&1
if ($LASTEXITCODE -eq 0) {
	$results["TYPES"] = "PASS"
	Write-Host "TYPES: PASS"
}
else {
	$results["TYPES"] = "FAIL"
	Write-Host "TYPES: FAIL - found type errors"
}

# Read types report for details
$typesReport = if (Test-Path "build/types_report.txt") { Get-Content "build/types_report.txt" -Raw } else { "" }
$typeErrorCount = ($typesReport | Select-String -Pattern "TypeError" -AllMatches).Matches.Count
$syntaxErrorCount = ($typesReport | Select-String -Pattern "SyntaxError" -AllMatches).Matches.Count
$lintWarningCount = ($typesReport | Select-String -Pattern "LocalUnused|ImportUnused|LintError|Warning" -AllMatches).Matches.Count
$details.typesErrorCount = $typeErrorCount
$details.typesSyntaxErrorCount = $syntaxErrorCount
$details.typesLintWarningCount = $lintWarningCount

# Step 4: BOM check
Write-Host "Step 4: BOM check..."
$bomList = @()
Get-ChildItem -Path Scripts -Filter "*.lua" -Recurse | ForEach-Object {
	$bytes = [System.IO.File]::ReadAllBytes($_.FullName)
	if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
		$bomList += $_.FullName
		$results["BOM"] = "FAIL"
	}
}
$details.bomFiles = $bomList
if ($results["BOM"] -eq "PASS") {
	Write-Host "BOM: PASS"
}
else {
	Write-Host "BOM: FAIL - found BOM in files"
}

# Step 5: BUILD
Write-Host "Step 5: BUILD..."
$buildOutput = rojo build -o build/Delvers.rbxlx 2>&1
if ($LASTEXITCODE -ne 0) {
	$results["BUILD"] = "FAIL"
	Write-Host "BUILD: FAIL"
}
else {
	Write-Host "BUILD: PASS"
}

# Step 6: SNAPSHOT
Write-Host "Step 6: SNAPSHOT..."
$snapshotOutput = .\make-snapshot.ps1 2>&1
if ($LASTEXITCODE -ne 0) {
	$results["SNAPSHOT"] = "FAIL"
	Write-Host "SNAPSHOT: FAIL"
}
else {
	Write-Host "SNAPSHOT: PASS"
}

# Step 7: SAFETY
Write-Host "Step 6: SAFETY..."
git add -A | Out-Null
$stagedFiles = git diff --cached --name-only
$details.stagedFiles = $stagedFiles

$safetyFail = $false
foreach ($file in $stagedFiles) {
	# Check for disallowed extensions
	if ($file -match '\.(zip|rbxl|rbxlx)$') {
		$results["SAFETY"] = "FAIL"
		$safetyFail = $true
		Write-Host "SAFETY: FAIL - disallowed extension: $file"
		break
	}
	
	# Check for disallowed names
	if ($file -imatch "token|secret|password|key") {
		$results["SAFETY"] = "FAIL"
		$safetyFail = $true
		Write-Host "SAFETY: FAIL - disallowed name: $file"
		break
	}
	
	# Check file size
	$fullPath = Join-Path (Get-Location) $file
	if (Test-Path $fullPath) {
		$fileSize = (Get-Item $fullPath).Length
		if ($fileSize -gt 5242880) {  # 5 MB
			$results["SAFETY"] = "FAIL"
			$safetyFail = $true
			Write-Host "SAFETY: FAIL - file too large: $file ($fileSize bytes)"
			break
		}
	}
}

if (-not $safetyFail) {
	Write-Host "SAFETY: PASS"
}

# Step 7: COMMIT
Write-Host "Step 7: COMMIT..."
$allPassExceptCommit = $true
foreach ($step in @("SYNTAX", "TYPES", "BOM", "BUILD", "SNAPSHOT", "SAFETY")) {
	if ($results[$step] -ne "PASS") {
		$allPassExceptCommit = $false
		break
	}
}

if ($allPassExceptCommit -and $stagedFiles.Count -gt 0) {
	$commitOutput = git commit -m $Message 2>&1
	if ($LASTEXITCODE -eq 0) {
		$commitHashLine = $commitOutput | Select-String -Pattern "^\["
		if ($commitHashLine) {
			$hash = $commitHashLine -replace "^\[main.*?\s+(\w+)\].*$", '$1'
			$details.commitHash = $hash.Trim()
		}
		Write-Host "COMMIT: PASS - $($details.commitHash)"
	}
	else {
		$results["COMMIT"] = "FAIL"
		Write-Host "COMMIT: FAIL"
	}
}
elseif ($stagedFiles.Count -eq 0) {
	$details.commitHash = "no changes"
	Write-Host "COMMIT: PASS (no changes)"
}
else {
	$results["COMMIT"] = "FAIL"
	Write-Host "COMMIT: FAIL - prior checks failed"
}

# Step 8: PATCH
Write-Host "Step 8: PATCH..."
if ($details.commitHash -and $details.commitHash -ne "no changes") {
	git show HEAD --output=build/last_change.patch | Out-Null
}
else {
	git diff HEAD --output=build/working_change.patch | Out-Null
}

if ($details.commitHash -and $details.commitHash -ne "no changes") {
	$statOutput = git show --stat HEAD
}
else {
	$statOutput = git status --short
}
$statLines = if ($statOutput -is [array]) { $statOutput } else { @($statOutput) }
$statText = $statLines -join "`n"
[System.IO.File]::WriteAllText("build/last_change_stat.txt", $statText, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "PATCH: PASS"

# Step 9: REPORT
Write-Host "Step 9: REPORT..."

# Get list of changed files
$changedFilesList = ""
if ($details.commitHash -and $details.commitHash -ne "no changes") {
	$changed = git diff --name-only HEAD~1 HEAD
	if ($changed) {
		$changedFilesList = "Changed Files:`n" + (($changed | ForEach-Object { "  $_" }) -join "`n")
	}
}
else {
	$changed = git status --short | ForEach-Object { $_.Substring(3) }
	if ($changed) {
		$changedFilesList = "Changed Files:`n" + (($changed | ForEach-Object { "  $_" }) -join "`n")
	}
}

$reportText = @"
Date: $(Get-Date -Format "yyyy-MM-dd HH:mm:ss")
Message: $Message

Steps:
- SYNTAX: $($results["SYNTAX"])
- TYPES: $($results["TYPES"])
- BOM: $($results["BOM"])
- BUILD: $($results["BUILD"])
- SNAPSHOT: $($results["SNAPSHOT"])
- SAFETY: $($results["SAFETY"])
- COMMIT: $($results["COMMIT"])
- PATCH: $($results["PATCH"])
- REPORT: $($results["REPORT"])
- PACK: $($results["PACK"])
- PUSH: $(if ($Push) { $results["PUSH"] } else { "SKIPPED" })

Syntax Errors:
$(if ($details.syntaxErrors.Count -gt 0) { $details.syntaxErrors -join "`n" } else { "(none)" })

Types Analysis:
TypeError count: $($details.typesErrorCount)
SyntaxError count: $($details.typesSyntaxErrorCount)
LintError/Warning count: $($details.typesLintWarningCount)

BOM Files:
$(if ($details.bomFiles.Count -gt 0) { $details.bomFiles -join "`n" } else { "(none)" })

Commit Hash: $($details.commitHash)

$changedFilesList

Git Status:
$(git status --short)

--- Types Report ---
$(if (Test-Path "build/types_report.txt") { Get-Content "build/types_report.txt" -Raw } else { "(no report)" })
"@

[System.IO.File]::WriteAllText("build/review_report.txt", $reportText, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "REPORT: PASS"

# Step 10: PACK
Write-Host "Step 10: PACK..."
Add-Type -AssemblyName System.IO.Compression.FileSystem

$zipPath = "build/review_pack.zip"
if (Test-Path $zipPath) {
	Remove-Item $zipPath
}

$zip = [System.IO.Compression.ZipFile]::Open($zipPath, 1)

try {
	# Add review_report.txt
	[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "build/review_report.txt", "review_report.txt") | Out-Null
	
	# Add last_change_stat.txt
	[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "build/last_change_stat.txt", "last_change_stat.txt") | Out-Null
	
	# Add types_report.txt
	if (Test-Path "build/types_report.txt") {
		[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "build/types_report.txt", "types_report.txt") | Out-Null
	}
	
	# Add patch file
	if (Test-Path "build/last_change.patch") {
		[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "build/last_change.patch", "last_change.patch") | Out-Null
	}
	elseif (Test-Path "build/working_change.patch") {
		[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "build/working_change.patch", "working_change.patch") | Out-Null
	}
	
	# Add code_snapshot.txt if under 800KB
	if (Test-Path "build/code_snapshot.txt") {
		$snapshotSize = (Get-Item "build/code_snapshot.txt").Length
		if ($snapshotSize -lt 800000) {
			[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "build/code_snapshot.txt", "code_snapshot.txt") | Out-Null
		}
	}
	
	# Add changed .lua files
	if ($details.commitHash -and $details.commitHash -ne "no changes") {
		$changedFiles = git show --name-only --pretty="" HEAD | Where-Object { $_ -match '\.lua$' }
	}
	else {
		$changedFiles = git diff --name-only | Where-Object { $_ -match '\.lua$' }
	}
	
	foreach ($file in $changedFiles) {
		if (Test-Path $file) {
			$entryName = $file -replace '\\', '/'
			[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file, $entryName) | Out-Null
		}
	}
	
	# Check zip size
	$zip.Dispose()
	$zipSize = (Get-Item $zipPath).Length
	
	if ($zipSize -gt 900000) {
		Write-Host "PACK: WARNING - zip size ($zipSize bytes) exceeds 900KB"
		# Recreate without code_snapshot.txt first
		Remove-Item $zipPath
		$zip = [System.IO.Compression.ZipFile]::Open($zipPath, 1)
		
		[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "build/review_report.txt", "review_report.txt") | Out-Null
		[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "build/last_change_stat.txt", "last_change_stat.txt") | Out-Null
		
		if (Test-Path "build/types_report.txt") {
			[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "build/types_report.txt", "types_report.txt") | Out-Null
		}
		
		if (Test-Path "build/last_change.patch") {
			[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "build/last_change.patch", "last_change.patch") | Out-Null
		}
		elseif (Test-Path "build/working_change.patch") {
			[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, "build/working_change.patch", "working_change.patch") | Out-Null
		}
		
		foreach ($file in $changedFiles) {
			if (Test-Path $file) {
				$entryName = $file -replace '\\', '/'
				[System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $file, $entryName) | Out-Null
			}
		}
		
		$zip.Dispose()
		$zipSize = (Get-Item $zipPath).Length
		
		if ($zipSize -gt 900000) {
			Write-Host "PACK: WARNING - still exceeds 900KB after removing snapshot"
		}
	}
	else {
		$zip.Dispose()
	}
	
	Write-Host "PACK: PASS"
}
catch {
	$results["PACK"] = "FAIL"
	Write-Host "PACK: FAIL - $_"
}

# Step 11: PUSH
Write-Host "Step 11: PUSH..."
if ($Push) {
	$allPass = $true
	foreach ($step in $results.Keys) {
		if ($results[$step] -ne "PASS") {
			$allPass = $false
			break
		}
	}
	
	if ($allPass) {
		$pushOutput = git push 2>&1
		if ($LASTEXITCODE -ne 0) {
			Write-Host "PUSH: FAIL"
			Write-Host $pushOutput
		}
		else {
			Write-Host "PUSH: PASS"
		}
	}
	else {
		Write-Host "PUSH: SKIPPED - not all steps passed"
	}
}
else {
	Write-Host "PUSH: SKIPPED (-Push not specified)"
}

# Step 12: SUMMARY
Write-Host "`n=== SUMMARY ==="
Write-Host "Step`t`tStatus"
Write-Host "----`t`t------"
Write-Host "SYNTAX`t`t$($results["SYNTAX"])"
Write-Host "TYPES`t`t$($results["TYPES"])"
Write-Host "BOM`t`t$($results["BOM"])"
Write-Host "BUILD`t`t$($results["BUILD"])"
Write-Host "SNAPSHOT`t$($results["SNAPSHOT"])"
Write-Host "SAFETY`t`t$($results["SAFETY"])"
Write-Host "COMMIT`t`t$($results["COMMIT"])"
Write-Host "PATCH`t`t$($results["PATCH"])"
Write-Host "REPORT`t`t$($results["REPORT"])"
Write-Host "PACK`t`t$($results["PACK"])"
Write-Host "PUSH`t`t$(if ($Push) { $results["PUSH"] } else { "SKIPPED" })"
Write-Host ""
Write-Host "Commit: $($details.commitHash)"

$patchFile = if (Test-Path "build/last_change.patch") { "build/last_change.patch" } else { "build/working_change.patch" }
$patchSize = if (Test-Path $patchFile) { (Get-Item $patchFile).Length } else { 0 }
$zipSize = if (Test-Path "build/review_pack.zip") { (Get-Item "build/review_pack.zip").Length } else { 0 }

Write-Host "Patch file: $patchSize bytes"
Write-Host "Zip: build/review_pack.zip ($zipSize bytes)"

# Exit code
$exitCode = 0
foreach ($step in $results.Keys) {
	if ($results[$step] -ne "PASS") {
		$exitCode = 1
		break
	}
}
exit $exitCode
