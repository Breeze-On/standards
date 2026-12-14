#Requires -Version 5.1
<#
.SYNOPSIS
  Asserts a product (or EAC) launchSettings.json HTTPS/HTTP ports match the STANDARDS localhost port registry.

.DESCRIPTION
  Dual-Host Runtime enforcement helper. Fails closed on missing registry entry, collision, or mismatch.
  Org SSOT: docs/local-development-scripts.md § Localhost port registry.

.PARAMETER RepoRoot
  Absolute path to the application repository root (contains src/*/Properties/launchSettings.json).

.PARAMETER RepositoryFolderName
  Optional override for registry key (defaults to leaf of RepoRoot). Must match a registry Owner folder name.
#>
param(
    [Parameter(Mandatory = $true)][string]$RepoRoot,
    [string]$RepositoryFolderName
)

$ErrorActionPreference = "Stop"

# Permanent registry — keep in sync with docs/local-development-scripts.md § Localhost port registry.
$registry = @(
    @{ Folder = "breezeon-system-admin-eac"; Https = 7261; Http = 5206 },
    @{ Folder = "breezeon-system-process-engine"; Https = 7281; Http = 5226 },
    @{ Folder = "breezeon-corp-fin-inv"; Https = 7271; Http = 5216 },
    @{ Folder = "breezeon-busops-const-qcr"; Https = 7272; Http = 5217 }
)

$RepoRoot = [System.IO.Path]::GetFullPath($RepoRoot).TrimEnd('\', '/')
if (-not (Test-Path -LiteralPath $RepoRoot -PathType Container)) {
    Write-Error "RepoRoot not found: $RepoRoot"
}

$folder = if ([string]::IsNullOrWhiteSpace($RepositoryFolderName)) {
    Split-Path -Leaf $RepoRoot
} else {
    $RepositoryFolderName.Trim()
}

$expected = $registry | Where-Object { $_.Folder -eq $folder } | Select-Object -First 1
if ($null -eq $expected) {
    Write-Error @"
Repository folder '$folder' is not in the STANDARDS localhost port registry.
Claim HTTPS/HTTP ports in standards/docs/local-development-scripts.md (same change set as launchSettings.json, README, README_AI, Entra redirects), then add the row to standards/scripts/assert-localhost-ports.ps1.
"@
}

$launchFiles = Get-ChildItem -LiteralPath $RepoRoot -Recurse -Filter "launchSettings.json" -File -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -match '\\Properties\\launchSettings\.json$' -and $_.FullName -notmatch '\\(bin|obj)\\' }
if ($null -eq $launchFiles -or @($launchFiles).Count -eq 0) {
    Write-Error "No Properties/launchSettings.json found under $RepoRoot"
}

$httpsPattern = 'https://localhost:(\d+)'
$httpPattern = 'http://localhost:(\d+)'
$foundHttps = $null
$foundHttp = $null
foreach ($file in $launchFiles) {
    $raw = Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8
    if ($raw -match $httpsPattern) { $foundHttps = [int]$Matches[1] }
    if ($raw -match $httpPattern) { $foundHttp = [int]$Matches[1] }
}

if ($null -eq $foundHttps -or $null -eq $foundHttp) {
    Write-Error "Could not parse HTTPS/HTTP localhost ports from launchSettings under $RepoRoot"
}

if ($foundHttps -ne $expected.Https -or $foundHttp -ne $expected.Http) {
    Write-Error ("Port mismatch for {0}: launchSettings has https={1} http={2}; registry requires https={3} http={4}." -f `
        $folder, $foundHttps, $foundHttp, $expected.Https, $expected.Http)
}

# Collision: another registry owner claims the same ports
foreach ($row in $registry) {
    if ($row.Folder -eq $folder) { continue }
    if ($row.Https -eq $foundHttps -or $row.Http -eq $foundHttp -or $row.Https -eq $foundHttp -or $row.Http -eq $foundHttps) {
        Write-Error ("Port collision: {0} ports overlap registry owner {1} (https={2} http={3})." -f `
            $folder, $row.Folder, $row.Https, $row.Http)
    }
}

Write-Host ("OK: {0} ports https={1} http={2} match STANDARDS registry." -f $folder, $foundHttps, $foundHttp) -ForegroundColor Green
exit 0
