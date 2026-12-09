$ErrorActionPreference = "Continue"

# Add rokit to PATH
$env:Path += ";$env:USERPROFILE\.rokit\bin"

Write-Host "Step a: Generate sourcemap..."
rojo sourcemap default.project.json --output sourcemap.json
if ($LASTEXITCODE -ne 0) {
	Write-Host "Failed to generate sourcemap"
	exit 1
}
Write-Host "Step a: PASS`n"

Write-Host "Step b: Download Roblox type definitions..."
$typeDefUrl1 = "https://luau-lsp.pages.dev/globalTypes.None.d.luau"
$typeDefUrl2 = "https://luau-lsp.pages.dev/type-definitions/globalTypes.None.d.luau"
$typeDefPath = "build\roblox.d.luau"

$downloaded = $false
try {
	Invoke-WebRequest -Uri $typeDefUrl1 -OutFile $typeDefPath -ErrorAction Stop
	$downloaded = $true
	Write-Host "Downloaded from URL 1"
}
catch {
	Write-Host "URL 1 failed, trying URL 2..."
	try {
		Invoke-WebRequest -Uri $typeDefUrl2 -OutFile $typeDefPath -ErrorAction Stop
		$downloaded = $true
		Write-Host "Downloaded from URL 2"
	}
	catch {
		Write-Host "ERROR: Both URLs failed"
		Write-Host $_.Exception.Message
		exit 2
	}
}

if ($downloaded) {
	Write-Host "Step b: PASS`n"
}

Write-Host "Step c: Run luau-lsp analyze..."
$output = luau-lsp analyze --sourcemap=sourcemap.json --definitions=build/roblox.d.luau --base-luaurc=.luaurc Scripts 2>&1
$outputLines = $output -split "`n"
$outputText = $outputLines -join "`n"
[System.IO.File]::WriteAllText("build\types_report.txt", $outputText, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Step c: PASS`n"

Write-Host "Step d: Analyze report..."
$typeErrorCount = ($outputLines | Select-String -Pattern "TypeError" | Measure-Object).Count
$syntaxErrorCount = ($outputLines | Select-String -Pattern "SyntaxError" | Measure-Object).Count
$lintWarningCount = ($outputLines | Select-String -Pattern "LocalUnused|ImportUnused|LintError|Warning" | Measure-Object).Count

Write-Host "TypeError count: $typeErrorCount"
Write-Host "SyntaxError count: $syntaxErrorCount"
Write-Host "LintError/Warning count: $lintWarningCount"
Write-Host ""
Write-Host "First 60 lines of report:"
Write-Host "========================"
$outputLines | Select-Object -First 60 | ForEach-Object { Write-Host $_ }
Write-Host "Step d: PASS`n"

Write-Host "Step e: Determine exit code..."
if ($typeErrorCount -eq 0 -and $syntaxErrorCount -eq 0) {
	Write-Host "No TypeError or SyntaxError found"
	exit 0
}
else {
	Write-Host "Found $typeErrorCount TypeError and $syntaxErrorCount SyntaxError"
	exit 1
}
