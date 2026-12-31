[CmdletBinding()]
param([switch]$FullMatrix,[switch]$Offline,[switch]$UseLocalDefaults,[ValidateSet('P2','P3','P4','P5','P6','P7')][string]$Phase='P2')
$ErrorActionPreference='Stop'
$root=(Resolve-Path "$PSScriptRoot/..").Path
Push-Location $root
try {
    if (!$env:AUDIVERIS_HOME -or !$env:JAVA_HOME) { throw 'Set AUDIVERIS_HOME and JAVA_HOME' }
    if (!$env:DUOSCORE_PYTHON) { $env:DUOSCORE_PYTHON=(Get-Command python.exe).Source }
    $runName=$Phase
    if ($Phase -in 'P5','P6','P7') { $runName="$Phase/$(Get-Date -Format 'yyyyMMdd-HHmmss')" }
    $out=New-Item "artifacts/verification/$runName" -ItemType Directory -Force
    $codes=Join-Path $out 'exit-codes.txt'
    Set-Content $codes "DuoScore $Phase $(Get-Date -Format o)"
    function Invoke-StageCheck([string]$name,[string]$exe,[string[]]$options,[int]$expected=0) {
        $log=Join-Path $out "$name.log"
        Write-Host "$exe $options"
        & $exe @options *> $log
        $status=$LASTEXITCODE
        Add-Content $codes "$status  $exe $options"
        if ($status -ne $expected) {
            Get-Content $log -Tail 30
            throw "Unexpected exit code $status in $name"
        }
    }
    $get=@('pub','get')
    if ($Offline) { $get+='--offline' }
    Invoke-StageCheck get flutter $get
    Invoke-StageCheck generate dart @('run','build_runner','build')
    Invoke-StageCheck format dart @('format','--output=none','--set-exit-if-changed','lib','test','integration_test','tool/verification')
    Invoke-StageCheck analyze flutter @('analyze','--no-pub')
    $tests=@('test','--no-pub','-r','expanded','--concurrency=1')
    if ($Phase -eq 'P4') { $tests+="--dart-define=P4_REPORT=$out" }
    if ($Phase -eq 'P5' -and !(Test-Path artifacts/verification/P4/baseline)) {
        $tests+="--dart-define=P4_REPORT=$root/artifacts/verification/P4"
    }
    if ($Phase -eq 'P6') { $tests+="--dart-define=P6_REPORT=$out" }
    Invoke-StageCheck unit flutter $tests
    $build=@('build','windows','--release','--no-pub')
    if ($UseLocalDefaults) {
        $build+=@("--dart-define=AUDIVERIS_HOME=$env:AUDIVERIS_HOME","--dart-define=JAVA_HOME=$env:JAVA_HOME","--dart-define=DUOSCORE_PYTHON=$env:DUOSCORE_PYTHON")
    }
    Invoke-StageCheck build flutter $build
    $flags=@('-d','windows',"--dart-define=PROJECT_ROOT=$root",'--no-pub','-r','expanded')
    if ($Phase -eq 'P7') {
        Invoke-StageCheck schema dart @('run','drift_dev','schema','dump','lib/data/database/workspace_database.dart',"$out/schema_v7.json")
        $vm=Join-Path (Split-Path (Get-Command flutter).Source) 'cache/dart-sdk/bin/dartvm.exe'
        $packages='--packages=.dart_tool/package_config.json'
        foreach ($point in 'beforeReplace','afterReplace') {
            Invoke-StageCheck "$point-crash" $vm @($packages,'tool/verification/p7_restart.dart','crash',$point,"$out/restart") 73
            Invoke-StageCheck "$point-recover" $vm @($packages,'tool/verification/p7_restart.dart','recover',$point,"$out/restart")
        }
        foreach ($action in 'generate','check') {
            Invoke-StageCheck "h-$action" $vm @($packages,'tool/verification/p7_templates.dart',$action,"$out/H")
        }
        Invoke-StageCheck roundtrip $vm @($packages,'tool/verification/p7_roundtrip.dart',"$out/ABC")
        foreach ($case in 'project','editor') {
            $reports=if ($case -eq 'editor') { "$runName/editor" } else { $runName }
            Invoke-StageCheck $case flutter (@('test',"integration_test/${case}_test.dart","--dart-define=REPORT_DIR=$reports")+$flags)
        }
        Invoke-StageCheck geometry $env:DUOSCORE_PYTHON @('tool/verification/p7_pdf.py',"$out")
        Invoke-StageCheck virtual powershell.exe @('-NoProfile','-File','tool/verification/p7_print.ps1',"$out")
        Invoke-StageCheck print $env:DUOSCORE_PYTHON @('tool/verification/p7_pdf.py',"$out",'printed')
        Invoke-StageCheck release $env:DUOSCORE_PYTHON @('tool/verification/p7_release.py',"$out")
        Get-Content $codes
        return
    }
    if ($Phase -eq 'P6') {
        Invoke-StageCheck schema dart @('run','drift_dev','schema','dump','lib/data/database/workspace_database.dart',"$out/schema_v6.json")
        foreach ($case in 'editor','layout','recognition','annotations') {
            Invoke-StageCheck $case flutter (@('test',"integration_test/${case}_test.dart","--dart-define=REPORT_DIR=$runName/$case")+$flags)
        }
        $vm=Join-Path (Split-Path (Get-Command flutter).Source) 'cache/dart-sdk/bin/dartvm.exe'
        $packages='--packages=.dart_tool/package_config.json'
        Invoke-StageCheck crash $vm @($packages,'tool/verification/p6_restart.dart','crash',"$out/restart") 73
        Invoke-StageCheck recover $vm @($packages,'tool/verification/p6_restart.dart','recover',"$out/restart")
        Invoke-StageCheck real $vm @($packages,'tool/verification/p6_real.dart',"$out/real")
        Get-Content $codes
        return
    }
    if ($Phase -eq 'P5') {
        Invoke-StageCheck schema dart @('run','drift_dev','schema','dump','lib/data/database/workspace_database.dart',"$out/schema_v6.json")
        foreach ($case in 'layout','recognition','annotations') {
            Invoke-StageCheck $case flutter (@('test',"integration_test/${case}_test.dart","--dart-define=REPORT_DIR=$runName/$case")+$flags)
        }
        $vm=Join-Path (Split-Path (Get-Command flutter).Source) 'cache/dart-sdk/bin/dartvm.exe'
        Invoke-StageCheck pages $vm @('--packages=.dart_tool/package_config.json','tool/verification/p5_pages.dart',"$out/real")
        Invoke-StageCheck m3 flutter @('test','tool/verification/p5_m3_test.dart',"--dart-define=P5_REPORT=$out",'--no-pub','-r','expanded')
        & "$PSScriptRoot/verification/p5_views.ps1" -Base "$out/real"
        Invoke-StageCheck report $env:DUOSCORE_PYTHON @('-m','tool.verification.p5_report',"$out")
        Get-Content $codes
        return
    }
    if ($Phase -eq 'P4') {
        Invoke-StageCheck engine flutter (@('test','integration_test/recognition_test.dart',"--dart-define=REPORT_DIR=P4/engine")+$flags)
        Invoke-StageCheck matrix flutter (@('test','integration_test/windows_test.dart',"--dart-define=REPORT_DIR=P4/matrix",'--dart-define=CHECK_MARKS=true')+$flags)
        Invoke-StageCheck keyboard flutter (@('test','integration_test/windows_test.dart',"--dart-define=REPORT_DIR=P4/keyboard",'--dart-define=CHECK_MARKS=true','--dart-define=KEYBOARD_MATRIX=true')+$flags)
        Invoke-StageCheck interaction flutter (@('test','integration_test/annotations_test.dart',"--dart-define=REPORT_DIR=P4/interaction")+$flags)
        Invoke-StageCheck schema dart @('run','drift_dev','schema','dump','lib/data/database/workspace_database.dart',"$out/schema_v6.json")
        Get-Content $codes
        return
    }
    Invoke-StageCheck window flutter (@('test','integration_test/recognition_test.dart',"--dart-define=REPORT_DIR=$Phase")+$flags)
    Invoke-StageCheck reader flutter (@('test','integration_test/windows_test.dart',"--dart-define=REPORT_DIR=$Phase/reader")+$flags)
    if ($FullMatrix) {
        $vm=Join-Path (Split-Path (Get-Command flutter).Source) 'cache/dart-sdk/bin/dartvm.exe'
        $packages='--packages=.dart_tool/package_config.json'
        $run=Join-Path $out (Get-Date -Format 'yyyyMMdd-HHmmss')
        Invoke-StageCheck schema dart @('run','drift_dev','schema','dump','lib/data/database/workspace_database.dart',"$out/schema_v6.json")
        if ($Phase -eq 'P3') {
            Invoke-StageCheck pages $vm @($packages,'tool/verification/p3_pages.dart',$run)
            Invoke-StageCheck digits $vm @($packages,'tool/verification/p3_digits.dart',$run)
            Invoke-StageCheck report $env:DUOSCORE_PYTHON @('-m','tool.verification.p3_report',$run)
            Get-Content $codes
            return
        }
        Invoke-StageCheck cold $vm @($packages,'tool/verification/p2_cold.dart',$run)
        Invoke-StageCheck report $env:DUOSCORE_PYTHON @('-m','tool.verification.p2_report',$run)
        Invoke-StageCheck live flutter @('test','tool/verification/p2_live_test.dart','--no-pub','-r','expanded')
        Invoke-StageCheck crash $vm @($packages,'tool/verification/p2_restart.dart','crash',"$run/restart") 73
        Invoke-StageCheck recover $vm @($packages,'tool/verification/p2_restart.dart','recover',"$run/restart")
    }
    Get-Content $codes
} finally {
    Pop-Location
}
