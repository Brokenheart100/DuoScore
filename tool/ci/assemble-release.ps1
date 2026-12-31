[CmdletBinding()]
param(
    [string]$Version = '',
    [string]$PortableDirectory = 'artifacts/portable',
    [string]$ReleaseDirectory = 'artifacts/release'
)
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Path (Split-Path -Path $PSScriptRoot -Parent) -Parent
Push-Location $repoRoot
try {
    if (-not $Version) {
        $Version = [regex]::Match((Get-Content -Raw -LiteralPath 'pubspec.yaml'), '(?m)^version:\s*([0-9]+\.[0-9]+\.[0-9]+)').Groups[1].Value
    }
    if (-not $Version) { throw 'Unable to resolve release version' }
    New-Item -ItemType Directory -Force -Path $ReleaseDirectory | Out-Null
    $portableZip = Join-Path $PortableDirectory "DuoScore-$Version-Windows-x64-Portable.zip"
    $portableManifest = Join-Path $PortableDirectory "DuoScore-$Version-Windows-x64-Portable.json"
    $appZip = Join-Path $ReleaseDirectory "DuoScore-$Version-Windows-x64-App.zip"
    foreach ($file in @($portableZip, $portableManifest, $appZip)) {
        if (-not (Test-Path -LiteralPath $file)) { throw "Missing release asset: $file" }
    }
    Copy-Item -LiteralPath $portableZip -Destination $ReleaseDirectory -Force
    Copy-Item -LiteralPath $portableManifest -Destination $ReleaseDirectory -Force
    $names = @(
        "DuoScore-$Version-Windows-x64-Portable.zip",
        "DuoScore-$Version-Windows-x64-Portable.json",
        "DuoScore-$Version-Windows-x64-App.zip"
    )
    $sumLines = foreach ($name in $names) {
        $full = Join-Path $ReleaseDirectory $name
        $hash = (Get-FileHash -LiteralPath $full -Algorithm SHA256).Hash.ToLowerInvariant()
        "$hash  $name"
    }
    $sumPath = Join-Path $ReleaseDirectory 'SHA256SUMS.txt'
    [System.IO.File]::WriteAllText(
        (Join-Path $repoRoot $sumPath),
        ($sumLines -join [Environment]::NewLine) + [Environment]::NewLine,
        (New-Object System.Text.UTF8Encoding($false))
    )
    Write-Host "Release assets assembled in $ReleaseDirectory"
    Get-Content -LiteralPath $sumPath | ForEach-Object { Write-Host $_ }
} finally {
    Pop-Location
}
