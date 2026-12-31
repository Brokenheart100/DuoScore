# Run in the Flutter project root. The Windows integration test opens a test window.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot/..").Path
Push-Location $root
try {
    $out = New-Item -Path 'artifacts/verification/P1' -ItemType Directory -Force
    $results = Join-Path $out 'exit-codes.txt'
    Set-Content $results "DuoScore P1 $(Get-Date -Format o)"
    function Invoke-ReaderCheck([string] $name, [string] $exe, [string[]] $options) {
        $log = Join-Path $out "$name.log"
        Write-Host "$exe $options"
        & $exe @options *> $log
        $status = $LASTEXITCODE
        Add-Content $results "$status  $exe $options"
        if ($status -ne 0) {
            Get-Content $log -Tail 36
            throw "$name failed (exit code $status)"
        }
    }

    Invoke-ReaderCheck get flutter @('pub','get')
    Invoke-ReaderCheck generate dart @('run','build_runner','build')
    Invoke-ReaderCheck format dart @('format','--output=none','--set-exit-if-changed','lib','test','integration_test')
    Invoke-ReaderCheck analyze flutter @('analyze')
    Invoke-ReaderCheck tests flutter @('test','-r','expanded','--concurrency=1')
    Invoke-ReaderCheck build flutter @('build','windows','--release')
    Invoke-ReaderCheck integration flutter @('test','integration_test/windows_test.dart','-d','windows',"--dart-define=PROJECT_ROOT=$root",'-r','expanded')
    if (Get-Command ffmpeg -ErrorAction SilentlyContinue) {
        Invoke-ReaderCheck recording ffmpeg @('-loglevel','error','-y','-framerate','5','-i',"$out/frames/%03d.png",'-frames:v','40','-vf','pad=ceil(iw/2)*2:ceil(ih/2)*2','-pix_fmt','yuv420p',"$out/recovery.mp4")
    }
    Get-Content $results
} finally {
    Pop-Location
}
