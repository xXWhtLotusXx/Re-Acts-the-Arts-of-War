# Runs the GUT suite headless and fails on anything short of a clean pass.
# GUT alone silently skips a test script that fails to parse, only calls a test
# with no assertions "risky", and merely reports orphans, hence the extra guards below.
#
# Usage:  powershell -ExecutionPolicy Bypass -File tools/run_tests.ps1   (Windows PowerShell 5.1)
#         pwsh tools/run_tests.ps1                                         (PowerShell 7, any platform)
# Godot is found through the GODOT_BIN environment variable, then `godot` or `godot4`
# on the PATH, then the maintainer's install folder.
# Exit code 0 means every guard passed.
#
# -ScanLogOnly <path> runs only the error-line guard on a saved Godot log (for
# example one downloaded from CI) and exits: 0 if it is clean.

param([string] $ScanLogOnly = '')

$ErrorActionPreference = 'Stop'

$maintainerGodotExecutable = 'D:\Users\Americo\Godot\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
$projectDirectory = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$temporaryDirectory = [System.IO.Path]::GetTempPath()
$resultsFile = Join-Path $temporaryDirectory 'react_test_results.xml'
$importLogFile = Join-Path $temporaryDirectory 'react_import.log'
$logFile = Join-Path $temporaryDirectory 'react_test_run.log'

function Find-GodotExecutable {
	if ($env:GODOT_BIN) {
		if (-not (Test-Path $env:GODOT_BIN)) { throw "GODOT_BIN is set to '$env:GODOT_BIN', which does not exist." }
		return $env:GODOT_BIN
	}
	foreach ($commandName in @('godot', 'godot4')) {
		$command = Get-Command $commandName -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
		if ($command) { return $command.Source }
	}
	if (Test-Path $maintainerGodotExecutable) { return $maintainerGodotExecutable }
	throw 'Godot 4.7.2 not found. Set GODOT_BIN to the Godot executable (on Windows, the _console.exe).'
}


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

# The only errors tests trigger on purpose. Each is recognised by its message
# and by where it came from; any other error, including the same message from
# anywhere else, fails the run.
# 1. test_abstract_classes_are_enforced.gd compiles, in memory (location
#    "gdscript://"), a class that skips an abstract method.
$expectedAbstractErrorPattern = 'must implement ".*" and other inherited abstract methods'
# 2. test_effect_runner.gd's "..._reports_a_mismatch" tests replay answers that
#    no longer fit; the runner must report it loudly. The backtrace names the test.
$expectedReplayMismatchPattern = '^ERROR: Replay mismatch: '
$expectedReplayMismatchSource = 'test_\w+_reports_a_mismatch \(res://tests/engine/test_effect_runner\.gd:'
# 3. tests/connection/ feeds hostile bytes to the message codec; Godot's decoder
#    logs its refusal (an object, or a value it can't read: one line, plus one
#    per level the value was nested in). Expected only when the backtrace runs
#    through the codec's decode inside a tests/connection/ test.
$expectedDecodeRefusalPattern = 'ERR_UNAUTHORIZED|Error when trying to decode Variant'
$expectedDecodeRefusalCodec = 'decode \(res://connection/variant_message_codec\.gd:'
$expectedDecodeRefusalTest = 'test_\w+ \(res://tests/connection/test_\w+\.gd:'

# 4. A failed TLS handshake while importing: the Godot AI editor add-on checks
#    GitHub for updates over HTTPS whenever the editor starts, the import
#    included, and that check can fail on a flaky network (seen on CI,
#    2026-12-06). Exempt only in the import log; the project's own code makes
#    no TLS connections (encryption comes with internet play).
$expectedImportTlsPattern = 'mbedtls error: returned -0x|TLS handshake error'

$errorLinePattern = 'SCRIPT ERROR|Parse Error|(^|\s)ERROR:'

# An error's own lines: everything after it up to the next error line (at most
# 20). Godot writes errors and their backtraces to one stream and GUT writes to
# the other; on Linux the two interleave, so a backtrace frame isn't always right
# after its error. A block never runs into the next error's lines.
function Get-ErrorBlock([string[]] $logLines, [int] $errorIndex) {
	$blockLines = New-Object System.Collections.Generic.List[string]
	$lastIndex = [Math]::Min($errorIndex + 20, $logLines.Count - 1)
	for ($index = $errorIndex + 1; $index -le $lastIndex; $index++) {
		if ($logLines[$index] -match $errorLinePattern) {
			break
		}
		$blockLines.Add($logLines[$index])
	}
	return ($blockLines -join "`n")
}

# Adds a guard failure for every unexpected error line in a Godot log.
function Add-ErrorLinesFromLog([string] $logPath, [string] $logName, [bool] $isImportLog = $false) {
	$logLines = @(Get-Content $logPath)
	for ($lineIndex = 0; $lineIndex -lt $logLines.Count; $lineIndex++) {
		$line = $logLines[$lineIndex]
		if ($line -match $errorLinePattern) {
			$block = Get-ErrorBlock $logLines $lineIndex
			$isExpectedAbstractError = ($line -match $expectedAbstractErrorPattern) -and ($block -match 'at: .*\(gdscript://')
			$isExpectedReplayMismatch = ($line -match $expectedReplayMismatchPattern) -and ($block -match $expectedReplayMismatchSource)
			$isExpectedDecodeRefusal = ($line -match $expectedDecodeRefusalPattern) -and ($block -match $expectedDecodeRefusalCodec) -and ($block -match $expectedDecodeRefusalTest)
			$isExpectedImportTls = $isImportLog -and ($line -match $expectedImportTlsPattern)
			if (-not ($isExpectedAbstractError -or $isExpectedReplayMismatch -or $isExpectedDecodeRefusal -or $isExpectedImportTls)) {
				$guardFailures.Add("$logName line $($lineIndex + 1): $line")
			}
		}
	}
}

if ($ScanLogOnly) {
	Add-ErrorLinesFromLog $ScanLogOnly 'Given log'
	if ($guardFailures.Count -eq 0) {
		Write-Host "CLEAN: no unexpected error lines in $ScanLogOnly"
		exit 0
	}
	Write-Host "FAILED: $($guardFailures.Count) unexpected error line(s):"
	$guardFailures | ForEach-Object { Write-Host "  - $_" }
	exit 1
}

# Only a real run needs Godot; scanning a saved log doesn't.
$godotExecutable = Find-GodotExecutable
Write-Host "Using Godot: $godotExecutable"

# 1. Import the project, so a fresh clone has its class-name cache.
Write-Section 'Importing project'
$importExitCode = Invoke-Godot @('--import') $importLogFile
if ($importExitCode -ne 0) {
	Get-Content $importLogFile | Write-Host
	Write-Host "Import failed with exit code $importExitCode."
	exit 1
}
Add-ErrorLinesFromLog $importLogFile 'Import log' $true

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
