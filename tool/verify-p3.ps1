[CmdletBinding()]
param([switch]$UseLocalDefaults,[switch]$Offline,[switch]$SkipPages)
$ErrorActionPreference='Stop'
& "$PSScriptRoot/verify-p2.ps1" -Phase P3 -UseLocalDefaults:$UseLocalDefaults -Offline:$Offline -FullMatrix:(!$SkipPages)
