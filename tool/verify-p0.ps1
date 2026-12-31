[CmdletBinding()]
param(
    [ValidateRange(1,4)] [int]$Workers = 1,
    [string]$RunId = (Get-Date -Format "yyyyMMdd-HHmmss")
)
$ErrorActionPreference = "Stop"
if ($RunId -notmatch '^[a-zA-Z0-9_-]+$') { throw "Invalid run ID" }
if (!$env:AUDIVERIS_HOME -or !$env:JAVA_HOME) { throw "Set AUDIVERIS_HOME and JAVA_HOME first" }
foreach ($file in @("$env:AUDIVERIS_HOME/app/audiveris.jar","$env:JAVA_HOME/bin/javac.exe")) {
    if (!(Test-Path -LiteralPath $file)) { throw "Missing $file" }
}
function Invoke-ProbePython {
    & python @args
    if ($LASTEXITCODE -ne 0) { throw "Python failed ($LASTEXITCODE): $args" }
}
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    $out="artifacts/verification/P0/$RunId"
    if (Test-Path -LiteralPath $out) { throw "Use a new run ID" }
    if (!(Test-Path -LiteralPath test/fixtures/p0/outline.pdf)) { throw "Missing fixtures" }
    Invoke-ProbePython -m pytest -q test/test_p0.py
    Invoke-ProbePython -m tool.verification.batch $out --workers $Workers
    Invoke-ProbePython -m tool.verification.geometry $out
    Invoke-ProbePython -m tool.omr_probe test/fixtures/p0/outline.pdf --output "$out/outline"
    Invoke-ProbePython -m tool.verification.cache $out
    Invoke-ProbePython -m tool.verification.metrics $out
    Invoke-ProbePython -m tool.overlay_probe.render $out
    Invoke-ProbePython -m tool.verification.evidence $out
    Write-Host "Automatic checks complete. See $out/index.html and $out/review.html for manual review."
} finally {
    Pop-Location
}
