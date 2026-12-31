[CmdletBinding()]
param(
    [string]$Root = 'build/ci-runtime',
    [string]$AudiverisUrl = 'https://github.com/Audiveris/audiveris/releases/download/5.11.0/Audiveris-5.11.0-windowsConsole-x86_64.msi',
    [string]$AudiverisSha256 = '5f1b4e96a12c53c7da426814b76e599363c4181e291855996e0a6878dda95f71',
    [string]$JdkUrl = 'https://github.com/adoptium/temurin25-binaries/releases/download/jdk-25.0.4.1%2B1/OpenJDK25U-jdk_x64_windows_hotspot_25.0.4.1_1.zip',
    [string]$JdkSha256 = '00c847d804f4a78e9f04f2683faf14fed898535b177b7fc704486cb0284e9283'
)
$ErrorActionPreference = 'Stop'
$expectedJarSha256 = '47d8e482d6566ebb64d5e8bd121f6a381ca8cef27521000b861885a19413b428'
$rootFull = [System.IO.Path]::GetFullPath($Root)
$downloads = Join-Path $rootFull 'downloads'
$extract = Join-Path $rootFull 'extract'
New-Item -ItemType Directory -Force -Path $downloads, $extract | Out-Null

function Add-GitHubLine {
    param([string]$Path, [string]$Line)
    if ($Path) {
        [System.IO.File]::AppendAllText($Path, $Line + "`n", (New-Object System.Text.UTF8Encoding($false)))
    }
}

function Get-PinnedFile {
    param([string]$Name, [string]$Url, [string]$Sha256)
    $path = Join-Path $downloads $Name
    if (Test-Path -LiteralPath $path) {
        $cached = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($cached -eq $Sha256) {
            Write-Host "Using cached $Name"
            return $path
        }
        Write-Host "Discarding stale cached $Name"
        Remove-Item -LiteralPath $path -Force
    }
    Write-Host "Downloading $Name ..."
    & curl.exe -fsSL --retry 3 --retry-delay 2 -o $path $Url
    if ($LASTEXITCODE -ne 0) { throw "Failed to download $Url" }
    $actual = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -ne $Sha256) {
        Remove-Item -LiteralPath $path -Force
        throw "SHA-256 mismatch for $Name : expected $Sha256, got $actual"
    }
    return $path
}

$msi = Get-PinnedFile -Name 'Audiveris-5.11.0-windowsConsole-x86_64.msi' -Url $AudiverisUrl -Sha256 $AudiverisSha256
$jdkZip = Get-PinnedFile -Name 'OpenJDK25U-jdk_x64_windows_hotspot_25.0.4.1_1.zip' -Url $JdkUrl -Sha256 $JdkSha256

# Extract Audiveris from the Windows console MSI with an administrative install.
# No system-wide install or registry changes are made.
$audiverisTarget = Join-Path $extract 'audiveris'
if (Test-Path -LiteralPath $audiverisTarget) { Remove-Item -LiteralPath $audiverisTarget -Recurse -Force }
New-Item -ItemType Directory -Force -Path $audiverisTarget | Out-Null
$msiLog = Join-Path $rootFull 'audiveris-msiexec.log'
Write-Host 'Extracting Audiveris 5.11.0 ...'
$msiArgs = @('/a', "`"$msi`"", '/qn', "TARGETDIR=`"$audiverisTarget`"", '/L*v', "`"$msiLog`"")
$process = Start-Process -FilePath 'msiexec.exe' -ArgumentList $msiArgs -Wait -PassThru -NoNewWindow
if ($process.ExitCode -ne 0) { throw "msiexec failed with exit code $($process.ExitCode); see $msiLog" }
$jar = Get-ChildItem -LiteralPath $audiverisTarget -Recurse -Filter 'audiveris.jar' |
    Where-Object { $_.Directory.Name -eq 'app' } |
    Select-Object -First 1
if (-not $jar) { throw "audiveris.jar was not extracted under $audiverisTarget" }
$jarHash = (Get-FileHash -LiteralPath $jar.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
if ($jarHash -ne $expectedJarSha256) { throw "Unexpected Audiveris JAR SHA-256: $jarHash" }
$audiverisHome = Split-Path -Path $jar.Directory.FullName -Parent
Write-Host "Audiveris JAR SHA-256 verified: $jarHash"

# Extract the pinned Eclipse Temurin JDK 25 zip.
$jdkTarget = Join-Path $extract 'jdk'
if (Test-Path -LiteralPath $jdkTarget) { Remove-Item -LiteralPath $jdkTarget -Recurse -Force }
New-Item -ItemType Directory -Force -Path $jdkTarget | Out-Null
Write-Host 'Extracting JDK 25 ...'
Expand-Archive -LiteralPath $jdkZip -DestinationPath $jdkTarget -Force
$release = Get-ChildItem -LiteralPath $jdkTarget -Recurse -Filter 'release' -File |
    Where-Object { Test-Path -LiteralPath (Join-Path $_.Directory.FullName 'bin\javac.exe') } |
    Select-Object -First 1
if (-not $release) { throw 'JDK release file not found after extraction' }
$jdkHome = $release.Directory.FullName
$releaseText = Get-Content -Raw -LiteralPath $release.FullName
if ($releaseText -notmatch 'JAVA_VERSION="25\.' -or $releaseText -notmatch 'OS_ARCH="x86_64"') {
    throw 'Extracted JDK is not the expected x64 JDK 25 build'
}

Write-Host "AUDIVERIS_HOME=$audiverisHome"
Write-Host "JAVA_HOME=$jdkHome"
Add-GitHubLine -Path $env:GITHUB_ENV -Line "AUDIVERIS_HOME=$audiverisHome"
Add-GitHubLine -Path $env:GITHUB_ENV -Line "JAVA_HOME=$jdkHome"
Add-GitHubLine -Path $env:GITHUB_OUTPUT -Line "audiveris_home=$audiverisHome"
Add-GitHubLine -Path $env:GITHUB_OUTPUT -Line "jdk_home=$jdkHome"
