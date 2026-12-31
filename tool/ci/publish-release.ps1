[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$Tag,
    [Parameter(Mandatory = $true)][string]$Version,
    [string]$Commit = $env:GITHUB_SHA,
    [string]$Repository = $env:GITHUB_REPOSITORY,
    [string]$ServerUrl = $env:GITHUB_SERVER_URL,
    [string]$RunId = $env:GITHUB_RUN_ID,
    [string]$AssetsDirectory = 'artifacts/release',
    [string]$NotesPath = 'artifacts/release/release-notes.md',
    [switch]$Draft,
    [switch]$Prerelease,
    [switch]$GenerateOnly
)
$ErrorActionPreference = 'Stop'
$assetsFull = [System.IO.Path]::GetFullPath($AssetsDirectory)
$portableZip = Join-Path $assetsFull "DuoScore-${Version}-Windows-x64-Portable.zip"
$portableManifest = Join-Path $assetsFull "DuoScore-${Version}-Windows-x64-Portable.json"
$appZip = Join-Path $assetsFull "DuoScore-${Version}-Windows-x64-App.zip"
$sumsFile = Join-Path $assetsFull 'SHA256SUMS.txt'
foreach ($required in @($portableZip, $portableManifest, $appZip, $sumsFile)) {
    if (-not (Test-Path -LiteralPath $required)) { throw "Missing release asset: $required" }
}

# Validate the manifest matches the actual portable archive before publishing.
$manifest = Get-Content -Raw -LiteralPath $portableManifest | ConvertFrom-Json
$portableHash = (Get-FileHash -LiteralPath $portableZip -Algorithm SHA256).Hash.ToLowerInvariant()
if ($manifest.sha256 -and ($manifest.sha256.ToString().ToLowerInvariant() -ne $portableHash)) {
    throw "Portable manifest SHA-256 does not match archive: manifest=$($manifest.sha256) actual=$portableHash"
}
if ($manifest.bytes -and ([int64]$manifest.bytes -ne (Get-Item -LiteralPath $portableZip).Length)) {
    throw 'Portable manifest byte size does not match archive'
}

# Release notes: previous tag's changes + reproducible build details.
$tags = @(& git tag --sort=-version:refname)
$previousTag = $tags | Where-Object { $_ -match '^v[0-9]' -and $_ -ne $Tag } | Select-Object -First 1
$range = if ($previousTag) { "$previousTag..HEAD" } else { '-n 25' }
$changes = @(& git log --pretty=format:'- %h %s' $range)
if (-not $changes -or $changes.Count -eq 0) { $changes = @('- (no commit list available)') }
$displayCommit = if ($Commit) { $Commit } else { 'unknown' }
$workflowUrl = if ($ServerUrl -and $Repository -and $RunId) { "$ServerUrl/$Repository/actions/runs/$RunId" } else { '(local build)' }
$lines = @(
    "DuoScore $Version · Windows x64",
    '',
    '## 下载 / Assets',
    "- DuoScore-${Version}-Windows-x64-Portable.zip — 完整离线包（内置 Audiveris、JDK、Python 与导出依赖），解压后运行 duoscore.exe。",
    "- DuoScore-${Version}-Windows-x64-App.zip — 仅应用构建；阅读与原谱标注可用，识别和 PDF 导出需另配本机环境（见 README）。",
    "- DuoScore-${Version}-Windows-x64-Portable.json — 完整包清单、文件大小与 SHA-256。",
    '- SHA256SUMS.txt — 全部发布资产的 SHA-256 校验和。',
    '',
    '## 完整包内置运行环境 / Bundled runtime',
    '- Audiveris 5.11.0（Windows console x64，audiveris.jar SHA-256 47d8e482d6566ebb64d5e8bd121f6a381ca8cef27521000b861885a19413b428）',
    '- Eclipse Temurin JDK 25.0.4.1+1（x64）',
    '- Python 3.14（x64）· PyMuPDF 2.3 · fontTools 4.62.1',
    '- 构建镜像内的 x64 Visual C++ 运行库（msvcp140.dll 等）',
    '',
    '## 变更 / Changes',
    $changes,
    '',
    '## 构建 / Build',
    "- Commit: $displayCommit",
    "- Workflow run: $workflowUrl",
    '- 校验方式：Get-FileHash -Algorithm SHA256 <asset> 与 SHA256SUMS.txt 对照；或使用 artifact 的 .sha256 文件。',
    '- 本发布由 GitHub Actions 自动构建，未做代码签名；Windows 可能显示 SmartScreen 提示。',
    ''
)
$flat = foreach ($entry in $lines) {
    if ($entry -is [array]) { $entry -join [Environment]::NewLine } else { [string]$entry }
}
$notes = $flat -join [Environment]::NewLine
[System.IO.File]::WriteAllText($NotesPath, $notes, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "Release notes written to $NotesPath"
if ($GenerateOnly) { return }
if (-not $Repository) { throw 'Repository is required for publishing (set GITHUB_REPOSITORY).' }

$assetFiles = @(Get-ChildItem -LiteralPath $assetsFull -File |
    Where-Object { $_.Extension -in '.zip', '.json', '.txt' -and $_.Name -ne 'release-notes.md' } |
    Sort-Object Name |
    ForEach-Object { $_.FullName })

# Always build complete argument arrays: mixing an array splat with explicit
# subcommands duplicates the leading words (gh sees "release create release create ...").
& gh @('api', "repos/$Repository/releases/tags/$Tag") *> $null
$exists = ($LASTEXITCODE -eq 0)
$draftValue = if ($Draft) { 'true' } else { 'false' }
$preValue = if ($Prerelease) { 'true' } else { 'false' }
if ($exists) {
    Write-Host "Updating existing release $Tag (draft=$draftValue, prerelease=$preValue) ..."
    $editArgs = @('release', 'edit', $Tag, '--title', "DuoScore $Version", '--notes-file', $NotesPath, "--draft=$draftValue", "--prerelease=$preValue")
    & gh @editArgs
    if ($LASTEXITCODE -ne 0) { throw "gh release edit failed ($LASTEXITCODE)" }
    $uploadArgs = @('release', 'upload', $Tag) + $assetFiles + @('--clobber')
    & gh @uploadArgs
    if ($LASTEXITCODE -ne 0) { throw "gh release upload failed ($LASTEXITCODE)" }
} else {
    Write-Host "Creating release $Tag (draft=$draftValue, prerelease=$preValue) ..."
    $createArgs = @('release', 'create', $Tag) + $assetFiles + @(
        '--title', "DuoScore $Version",
        '--notes-file', $NotesPath,
        '--target', $displayCommit
    )
    if ($Draft) { $createArgs += '--draft' }
    if ($Prerelease) { $createArgs += '--prerelease' }
    & gh @createArgs
    if ($LASTEXITCODE -ne 0) { throw "gh release create failed ($LASTEXITCODE)" }
}
Write-Host "Release $Tag published (draft=$draftValue). Asset count: $($assetFiles.Count)"
