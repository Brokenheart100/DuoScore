[CmdletBinding()]
param(
    [string]$AudiverisHome = $env:AUDIVERIS_HOME,
    [string]$Jdk = $env:JAVA_HOME,
    [string]$Python = $env:DUOSCORE_PYTHON,
    [switch]$Launch
)
$ErrorActionPreference = 'Stop'
function Confirm-LocalFile([string]$Root, [string]$Relative, [string]$Setting) {
    if ([string]::IsNullOrWhiteSpace($Root)) { throw "Set $Setting first" }
    $path = Join-Path $Root $Relative
    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw "Missing $path. Check $Setting." }
    return (Resolve-Path -LiteralPath $path).Path
}
$jar = Confirm-LocalFile $AudiverisHome 'app\audiveris.jar' 'AUDIVERIS_HOME'
$java = Confirm-LocalFile $Jdk 'bin\java.exe' 'JAVA_HOME'
$javac = Confirm-LocalFile $Jdk 'bin\javac.exe' 'JAVA_HOME'
if (!$Python) { $Python = 'python.exe' }
$Python = (Get-Command $Python -CommandType Application | Select-Object -First 1).Source
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [IO.Compression.ZipFile]::OpenRead($jar)
try {
    foreach ($font in 'res/Primus.ttf','res/Leland.otf','res/Bravura.otf') {
        if ($zip.GetEntry($font).Length -le 0) { throw "Missing $font in $jar" }
        Write-Host "OK $font"
    }
} finally { $zip.Dispose() }
& $java -version
if ($LASTEXITCODE) { throw 'Cannot start java' }
& $javac -version
if ($LASTEXITCODE) { throw 'Cannot start javac' }
& $Python -I -c "import pymupdf, fontTools, sys; print(sys.executable, pymupdf.VersionBind, fontTools.__version__)"
if ($LASTEXITCODE) { throw 'Check Python packages in isolated mode (-I)' }
Write-Host 'Offline dependency check passed.'
if ($Launch) {
    $app = Confirm-LocalFile $PSScriptRoot 'duoscore.exe' 'release directory'
    $info = New-Object System.Diagnostics.ProcessStartInfo
    $info.UseShellExecute = $false
    $info.FileName = $app
    $info.WorkingDirectory = $PSScriptRoot
    $info.EnvironmentVariables['AUDIVERIS_HOME'] = (Resolve-Path -LiteralPath $AudiverisHome).Path
    $info.EnvironmentVariables['JAVA_HOME'] = (Resolve-Path -LiteralPath $Jdk).Path
    $info.EnvironmentVariables['DUOSCORE_PYTHON'] = $Python
    [void][System.Diagnostics.Process]::Start($info)
}
