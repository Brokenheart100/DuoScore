[CmdletBinding()]
param(
    [string]$OutputDirectory = 'artifacts/ci',
    [string]$ReleaseDirectory = 'build/windows/x64/runner/Release'
)
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -Parent
Push-Location $repoRoot
try {
    $pubspec = Get-Content -Raw -LiteralPath 'pubspec.yaml'
    $match = [regex]::Match($pubspec, '(?m)^version:\s*([0-9]+\.[0-9]+\.[0-9]+)')
    if (-not $match.Success) { throw 'Unable to read version from pubspec.yaml' }
    $version = $match.Groups[1].Value
    $releaseFull = [System.IO.Path]::GetFullPath($ReleaseDirectory)
    if (-not (Test-Path -LiteralPath (Join-Path $releaseFull 'duoscore.exe'))) {
        throw "Release build not found at $releaseFull; run flutter build windows --release first."
    }
    $outFull = [System.IO.Path]::GetFullPath($OutputDirectory)
    New-Item -ItemType Directory -Force -Path $outFull | Out-Null
    $baseName = "DuoScore-$version-Windows-x64-App"
    $zip = Join-Path $outFull "$baseName.zip"
    if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip -Force }

    $stageRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("duoscore-app-" + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Force -Path $stageRoot | Out-Null
    try {
        Copy-Item -Path (Join-Path $releaseFull '*') -Destination $stageRoot -Recurse -Force
        Get-ChildItem -LiteralPath $stageRoot -Recurse -File | Where-Object {
            $_.Extension -in '.pdb', '.log' -or $_.Name -eq 'native_assets.json'
        } | Remove-Item -Force
        Get-ChildItem -LiteralPath $stageRoot -Recurse -Directory | Where-Object {
            $_.Name -eq '__pycache__'
        } | Remove-Item -Recurse -Force
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [System.IO.Compression.ZipFile]::CreateFromDirectory(
            $stageRoot,
            $zip,
            [System.IO.Compression.CompressionLevel]::Optimal,
            $false
        )
    } finally {
        Remove-Item -LiteralPath $stageRoot -Recurse -Force -ErrorAction SilentlyContinue
    }

    $hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
    $shaFile = Join-Path $outFull "$baseName.sha256"
    "$hash  $baseName.zip" | Set-Content -LiteralPath $shaFile -Encoding ascii
    Write-Host "App package: $zip"
    Write-Host "Bytes: $((Get-Item -LiteralPath $zip).Length)"
    Write-Host "SHA-256: $hash"
} finally {
    Pop-Location
}
