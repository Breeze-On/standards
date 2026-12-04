#Requires -Version 5.1
<#
.SYNOPSIS
  Platform standard: install Schema Rebuild governance git hooks (Layer 2 pre-push).

.DESCRIPTION
  Copies the shared pre-push hook into the target repo's .githooks/ and configures
  git core.hooksPath. Identical behavior for every schema-owning repository.
  Not optional — repository bootstrap/setup must invoke this by default.
#>
param(
    [Parameter(Mandatory = $true)][string]$RepoRoot
)

$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path -LiteralPath $RepoRoot).Path
$templatesRoot = $PSScriptRoot
$hookSource = Join-Path $templatesRoot "hooks\pre-push"
if (-not (Test-Path -LiteralPath $hookSource)) {
    Write-Error "Missing shared hook template: $hookSource"
}

$assertScript = Join-Path $RepoRoot "scripts\assert-schema-rebuild-current.ps1"
if (-not (Test-Path -LiteralPath $assertScript)) {
    Write-Error @"
Missing $assertScript.
Schema-owning repositories must provide scripts/assert-schema-rebuild-current.ps1 before installing hooks.
"@
}

$hooksDir = Join-Path $RepoRoot ".githooks"
if (-not (Test-Path -LiteralPath $hooksDir)) {
    New-Item -ItemType Directory -Path $hooksDir | Out-Null
}

$hookDest = Join-Path $hooksDir "pre-push"
Copy-Item -LiteralPath $hookSource -Destination $hookDest -Force

# Ensure executable bit for Git Bash / Unix (best-effort on Windows).
try {
    & git -C $RepoRoot update-index --chmod=+x -- ".githooks/pre-push" 2>$null
} catch { }

$gitDir = Join-Path $RepoRoot ".git"
if (-not (Test-Path -LiteralPath $gitDir)) {
    Write-Error "Not a git repository: $RepoRoot"
}

& git -C $RepoRoot config core.hooksPath .githooks
if ($LASTEXITCODE -ne 0) {
    Write-Error "Failed to set core.hooksPath=.githooks"
}

Write-Host "Schema governance hooks installed (core.hooksPath=.githooks)." -ForegroundColor Green
Write-Host "Pre-push will fail if sql/current_model.sql is stale. Run .\scripts\export-schema-rebuild.ps1 to fix."
