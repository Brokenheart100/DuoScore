[CmdletBinding()]
param([switch]$UseLocalDefaults)
$ErrorActionPreference='Stop'
Push-Location (Split-Path $PSScriptRoot -Parent)
try {
    $name = 'P8-' + (Get-Date -Format 'yyyyMMdd-HHmmss')
    $out = (New-Item -ItemType Directory "artifacts/verification/$name").FullName
    function Invoke-P8Stage([string]$Label,[string]$Program,[string[]]$Arguments) {
        Write-Host "Running $Label"
        & $Program @Arguments *> "$out/$Label.log"
        $code=$LASTEXITCODE
        Add-Content "$out/exit-codes.txt" "$code  $Program $Arguments"
        if($code -ne 0){throw "See $out/$Label.log"}
    }
    if (!(Test-Path artifacts/verification/P7/H/H.duoscore) -or !(Test-Path artifacts/verification/P4/baseline/A1-1.json)) {
        throw 'Prepare P4 baseline and P7 H.duoscore first.'
    }
    $python=(Get-Command python.exe).Source
    $vm=Join-Path (Split-Path (Get-Command flutter).Source) 'cache/dart-sdk/bin/dartvm.exe'
    Invoke-P8Stage deps powershell.exe @('-NoProfile','-File','tool/check-offline.ps1')
    Invoke-P8Stage get flutter @('pub','get','--offline')
    Invoke-P8Stage pythonTests $python @('-m','pytest','-q','test')
    Invoke-P8Stage generate dart @('run','build_runner','build')
    Invoke-P8Stage analyze flutter @('analyze','--no-pub')
    Invoke-P8Stage unit flutter @('test','--no-pub','--concurrency=1','-r','expanded')
    New-Item -ItemType Directory "$out/print/H" | Out-Null
    Copy-Item artifacts/verification/P7/H/H.duoscore "$out/print/H"
    foreach ($case in 'project','editor') {
        $report=if($case -eq 'editor'){"$name/print/editor"}else{"$name/print"}
        Invoke-P8Stage $case flutter @('test',"integration_test/${case}_test.dart","--dart-define=REPORT_DIR=$report",'-d','windows',"--dart-define=PROJECT_ROOT=$PWD",'--no-pub','-r','expanded')
    }
    Invoke-P8Stage geometry $python @('tool/verification/p7_pdf.py',"$out/print")
    Invoke-P8Stage virtual powershell.exe @('-NoProfile','-File','tool/verification/p7_print.ps1',"$out/print")
    Invoke-P8Stage print $python @('tool/verification/p7_pdf.py',"$out/print",'printed')
    $build=@('build','windows','--release','--no-pub','-t')
    try {
        Invoke-P8Stage qa flutter ($build+@('tool/verification/p8_window.dart'))
        Copy-Item build/windows/x64/runner/Release "$out/qa-reader" -Recurse
    } finally {
        $release=$build+@('lib/main.dart')
        if($UseLocalDefaults){
            $release+=@("--dart-define=AUDIVERIS_HOME=$env:AUDIVERIS_HOME","--dart-define=JAVA_HOME=$env:JAVA_HOME","--dart-define=DUOSCORE_PYTHON=$env:DUOSCORE_PYTHON")
        }
        Invoke-P8Stage release flutter $release
    }
    Invoke-P8Stage package $python @('tool/verification/p8_release.py',$out)
    Invoke-P8Stage fieldKit $python @('tool/verification/p8_field.py',$out)
    foreach ($case in 'window','smoke','migrate','abc','queueMissing','queue','cold','long') {
        Invoke-P8Stage $case $python @('tool/verification/p8_isolated.py',$case,$out)
    }
    Invoke-P8Stage migration $python @('tool/verification/p8_migrations.py',$out)
    Invoke-P8Stage offline $python @('-m','tool.verification.isolated_report',"$out/cold/cold","$out/queue/queue")
    foreach ($page in 'A1-1','A1-2','A2-1','A2-2','B-1','B-2','B-3','C-1','C-2') {
        New-Item -ItemType Directory "$out/real/$page" | Out-Null
        foreach ($file in 'result.json','ink.bin','input.png') {
            Copy-Item "$out/cold/cold/auto1/$page/$file" "$out/real/$page/$file"
        }
    }
    Invoke-P8Stage m3 flutter @('test','--no-pub','-r','expanded','tool/verification/p5_m3_test.dart',"--dart-define=P5_REPORT=$out")
    Invoke-P8Stage views powershell.exe @('-NoProfile','-File','tool/verification/p5_views.ps1','-Base',"$out/real")
    Invoke-P8Stage layout $python @('-m','tool.verification.p5_report',$out)
    Invoke-P8Stage replay $vm @('--packages=.dart_tool/package_config.json','tool/verification/p8_replay.dart',$out,"$out/long/g-work/recognition")
    Invoke-P8Stage performance $python @('tool/verification/p8_isolated.py','scroll',$out)
    Invoke-P8Stage metrics $python @('tool/verification/p8_metrics.py',$out)
    Write-Host "Evidence in $out"
} finally {
    Pop-Location
}
