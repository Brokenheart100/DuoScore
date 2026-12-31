[CmdletBinding()]
param(
    [string]$AudiverisHome = $env:AUDIVERIS_HOME,
    [string]$Jdk = $env:JAVA_HOME,
    [string]$Python = $env:DUOSCORE_PYTHON,
    [string]$Crt,
    [switch]$Offline,
    [switch]$Verify
)
$ErrorActionPreference = 'Stop'
function Invoke-PortableStep([string]$Program, [string[]]$Parameters) {
    & $Program @Parameters
    if ($LASTEXITCODE -ne 0) { throw "Failed: $Program $Parameters" }
}
Push-Location (Split-Path $PSScriptRoot -Parent)
try {
    if (!$Python) { $Python = 'python.exe' }
    if (!$AudiverisHome -or !$Jdk) { throw 'Set -AudiverisHome and -Jdk on the build machine.' }
    if (!$Crt) {
        $vswhere = Join-Path ([Environment]::GetFolderPath('ProgramFilesX86')) 'Microsoft Visual Studio\Installer\vswhere.exe'
        $vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
        if (!$vs) { throw 'Specify -Crt for the x64 Visual C++ redistributable directory.' }
        $Crt = Get-ChildItem "$vs\VC\Redist\MSVC\*\x64\Microsoft.VC*.CRT" -Directory |
            Where-Object { $_.Parent.Parent.Name -match '^\d+(\.\d+)+$' } |
            Sort-Object { [version]$_.Parent.Parent.Name } -Descending |
            Select-Object -First 1 -ExpandProperty FullName
    }
    if (!$Crt) { throw 'Missing Visual C++ redistributable. Specify -Crt.' }
    $out = Join-Path $PWD 'artifacts/portable'
    New-Item -ItemType Directory -Force -Path $out | Out-Null
    $pub = @('pub','get')
    if ($Offline) { $pub += '--offline' }
    Invoke-PortableStep flutter $pub
    $build = @('build','windows','--release','--no-pub','--target')
    try {
        if ($Verify) {
            $qa = Join-Path $out ('qa-' + [guid]::NewGuid().ToString('N'))
            Invoke-PortableStep flutter ($build + @('tool/verification/p8_window.dart'))
            Copy-Item -LiteralPath build/windows/x64/runner/Release -Destination $qa -Recurse
        }
    } finally {
        Invoke-PortableStep flutter ($build + @('lib/main.dart'))
    }
    Invoke-PortableStep $Python @('-I','tool/package_windows.py','--output',$out,
        '--omr',$AudiverisHome,'--jdk',$Jdk,'--crt',$Crt)
    if ($Verify) {
        $version = (Select-String '^version: ([\d.]+)' pubspec.yaml).Matches[0].Groups[1].Value
        $zip = Join-Path $out "DuoScore-$version-Windows-x64-Portable.zip"
        Invoke-PortableStep $Python @('tool/verification/portable.py',$zip,$qa)
    }
} finally {
    Pop-Location
}
