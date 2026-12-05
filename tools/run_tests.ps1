# Runs the GUT suite headless and fails on anything short of a clean pass.
# GUT alone silently skips a test script that fails to parse, only calls a test
# with no assertions "risky", and merely reports orphans, hence the extra guards below.
#
# Usage:  powershell -ExecutionPolicy Bypass -File tools/run_tests.ps1
# Exit code 0 means every guard passed.

$ErrorActionPreference = 'Stop'

$godotExecutable = 'D:\Users\Americo\Godot\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
$projectDirectory = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$resultsFile = Join-Path $env:TEMP 'react_test_results.xml'
$importLogFile = Join-Path $env:TEMP 'react_import.log'
$logFile = Join-Path $env:TEMP 'react_test_run.log'

$guardFailures = New-Object System.Collections.Generic.List[string]

function Write-Section([string] $title) {
	Write-Host ''
	Write-Host "=== $title ==="
}

# Runs Godot headless and writes its standard output and error streams to one file,
# in their original order, as UTF-8 text. Windows PowerShell 5.1 wraps each line a
# program writes to its error stream in an error record, so errors are not treated as
# fatal inside this function and every line is turned back into its text.
function Invoke-Godot([string[]] $godotArguments, [string] $outputFile) {
	$ErrorActionPreference = 'Continue'
	[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
	& $godotExecutable --headless --path $projectDirectory @godotArguments 2>&1 |
		ForEach-Object { "$_" } |
		Set-Content -Path $outputFile -Encoding utf8
	return $LASTEXITCODE
}

# Adds a guard failure for every error line in a Godot log. Errors from scripts a test
# compiles in memory on purpose (location "gdscript://") are skipped; GUT fails that
# test unless it asserts the error.
function Add-ErrorLinesFromLog([string] $logPath, [string] $logName) {
	$logLines = @(Get-Content $logPath)
	for ($lineIndex = 0; $lineIndex -lt $logLines.Count; $lineIndex++) {
		$line = $logLines[$lineIndex]
		if ($line -match 'SCRIPT ERROR|Parse Error|(^|\s)ERROR:') {
			$followingLine = if ($lineIndex + 1 -lt $logLines.Count) { $logLines[$lineIndex + 1] } else { '' }
			if ($followingLine -notmatch 'at: .*\(gdscript://') {
				$guardFailures.Add("$logName line $($lineIndex + 1): $line")
			}
		}
	}
}

# 1. Import the project, so a fresh clone has its class-name cache.
Write-Section 'Importing project'
$importExitCode = Invoke-Godot @('--import') $importLogFile
if ($importExitCode -ne 0) {
	Get-Content $importLogFile | Write-Host
	Write-Host "Import failed with exit code $importExitCode."
	exit 1
}
Add-ErrorLinesFromLog $importLogFile 'Import log'

# 2. Run GUT.
Write-Section 'Running GUT'
if (Test-Path $resultsFile) { Remove-Item $resultsFile -Force }
$gutExitCode = Invoke-Godot @('-s', 'addons/gut/gut_cmdln.gd', '-gconfig=res://.gutconfig.json', "-gjunit_xml_file=$resultsFile", '-gexit') $logFile
Get-Content $logFile | Write-Host
if ($gutExitCode -ne 0) {
	$guardFailures.Add("GUT exited with code $gutExitCode.")
}

# 3. Every reported test passed with at least one assertion.
Write-Section 'Checking JUnit results'
$testsGutRan = New-Object System.Collections.Generic.HashSet[string]
if (-not (Test-Path $resultsFile)) {
	$guardFailures.Add("No JUnit results file at $resultsFile.")
} else {
	[xml] $results = Get-Content $resultsFile -Raw
	foreach ($testCase in $results.SelectNodes('//testcase')) {
		$testName = "$($testCase.classname)::$($testCase.name)"
		[void] $testsGutRan.Add($testName)
		if ($testCase.status -ne 'pass') {
			$guardFailures.Add("Test $testName has status '$($testCase.status)', not 'pass'.")
		}
		if ([int] $testCase.assertions -lt 1) {
			$guardFailures.Add("Test $testName made no assertions.")
		}
	}
}

# 4. GUT ran exactly the tests that exist in the test files (catches skipped scripts).
#    Only top-level `func test_` functions count; this project does not use GUT's
#    inner test classes, and one would show up here as "GUT ran ... not found".
Write-Section 'Comparing with the test manifest'
$testsInFiles = New-Object System.Collections.Generic.HashSet[string]
$testsDirectory = Join-Path $projectDirectory 'tests'
foreach ($testFile in Get-ChildItem -Path $testsDirectory -Recurse -Filter 'test_*.gd') {
	$relativePath = $testFile.FullName.Substring($projectDirectory.Length + 1).Replace('\', '/')
	foreach ($match in Select-String -Path $testFile.FullName -Pattern '^func (test_\w+)\s*\(') {
		[void] $testsInFiles.Add("$relativePath::$($match.Matches[0].Groups[1].Value)")
	}
}
foreach ($testName in $testsInFiles) {
	if (-not $testsGutRan.Contains($testName)) {
		$guardFailures.Add("Test $testName exists in a file but GUT did not run it (script skipped or failed to load?).")
	}
}
foreach ($testName in $testsGutRan) {
	if (-not $testsInFiles.Contains($testName)) {
		$guardFailures.Add("GUT ran $testName but the manifest scan did not find it.")
	}
}
Write-Host "Manifest: $($testsInFiles.Count) tests in files, $($testsGutRan.Count) tests run by GUT."

# 5. No unexpected errors and no orphans in the test log. GUT prints an "Orphans"
#    totals line only when objects were left unfreed.
Write-Section 'Scanning the test log'
Add-ErrorLinesFromLog $logFile 'Test log'
foreach ($orphanLine in Select-String -Path $logFile -Pattern '^Orphans\s+\d+') {
	$guardFailures.Add("Test log reports orphans: $($orphanLine.Line.Trim())")
}

Write-Section 'Result'
if ($guardFailures.Count -gt 0) {
	Write-Host "FAILED: $($guardFailures.Count) guard failure(s):"
	foreach ($failure in $guardFailures) { Write-Host "  - $failure" }
	Write-Host "Full log: $logFile"
	exit 1
}
Write-Host "PASSED: all guards clean. Full log: $logFile"
exit 0
