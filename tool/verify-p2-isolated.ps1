# Run the real P2 engine and queue in capability-free Windows containers.
[CmdletBinding()]
param()
$ErrorActionPreference='Stop'
Push-Location (Resolve-Path "$PSScriptRoot/..")
try {
    if (!$env:AUDIVERIS_HOME -or !$env:JAVA_HOME) { throw 'Set AUDIVERIS_HOME and JAVA_HOME' }
    if (!$env:DUOSCORE_PYTHON) { $env:DUOSCORE_PYTHON=(Get-Command python.exe).Source }
    if (!(Test-Path '.dart_tool/lib/sqlite3.dll')) {throw 'Run the Flutter tests first to prepare SQLite'}
    $run=Get-Date -Format 'yyyyMMddHHmmss'
    $out='artifacts/verification/P2'
    New-Item -Type Directory -Path $out -Force | Out-Null
    foreach ($stage in @("queue$run","cold$run")) {
        & $env:DUOSCORE_PYTHON tool/verification/isolated_windows.py $stage *> "$out/$stage-host.log"
        $code=$LASTEXITCODE
        Get-Content "$out/$stage-host.log" -Tail 10
        if ($code -ne 0) { throw "$stage failed. Inspect $out/sandbox-$stage/probe.log" }
    }
    & $env:DUOSCORE_PYTHON -m tool.verification.isolated_report "$out/sandbox-cold$run/cold$run" "$out/sandbox-queue$run/queue$run"
    if ($LASTEXITCODE -ne 0) {throw 'Offline checks failed'}
} finally {
    Pop-Location
}
