[CmdletBinding()]
param([switch]$UseLocalDefaults,[switch]$Offline)
$ErrorActionPreference='Stop'
& "$PSScriptRoot/verify-p2.ps1" -Phase P5 -UseLocalDefaults:$UseLocalDefaults -Offline:$Offline