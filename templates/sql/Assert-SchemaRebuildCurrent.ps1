#Requires -Version 5.1
<#
.SYNOPSIS
  Layer 2 — Assert committed sql/current_model.sql matches a freshly regenerated deterministic script.

.DESCRIPTION
  No SQL Server, Docker, network, or GitHub. Caller regenerates into -RegeneratedPath
  (or supplies -RegenerateScript that writes that path), then this script compares.

.PARAMETER RepoRoot
  Schema-owning repository root.

.PARAMETER RegeneratedPath
  Path to a freshly written rebuild script (temp file).

.PARAMETER CommittedPath
  Path to committed sql/current_model.sql (default: RepoRoot/sql/current_model.sql).

.PARAMETER ScriptNames
  Allowlisted source file names (for BEGIN SOURCE marker checks).

.PARAMETER RequireOwnedSchemaCleanup
  Require owned-schema-cleanup prologue marker.
#>
param(
    [Parameter(Mandatory = $true)][string]$RepoRoot,
    [Parameter(Mandatory = $true)][string]$RegeneratedPath,
    [string]$CommittedPath = "",
    [string[]]$ScriptNames = @(),
    [switch]$RequireOwnedSchemaCleanup
)

$ErrorActionPreference = "Stop"

$here = $PSScriptRoot
. (Join-Path $here "SchemaRebuildCommon.ps1")

if ([string]::IsNullOrWhiteSpace($CommittedPath)) {
    $CommittedPath = Join-Path $RepoRoot "sql\current_model.sql"
}

Assert-NoForbiddenAlternateRebuildScript -RepoRoot $RepoRoot

if (-not (Test-Path -LiteralPath $CommittedPath)) {
    Write-Error "Missing committed schema rebuild script: $CommittedPath. Run .\scripts\export-schema-rebuild.ps1."
}
if (-not (Test-Path -LiteralPath $RegeneratedPath)) {
    Write-Error "Missing regenerated schema rebuild script: $RegeneratedPath"
}

Compare-SchemaRebuildScripts -ExpectedPath $RegeneratedPath -ActualPath $CommittedPath

if ($ScriptNames.Count -gt 0 -or $RequireOwnedSchemaCleanup) {
    Assert-SchemaRebuildSourceMarkers `
        -CommittedPath $CommittedPath `
        -ScriptNames $ScriptNames `
        -RequireOwnedSchemaCleanup:$RequireOwnedSchemaCleanup
}

Write-Host "OK: schema rebuild script is current (deterministic compare)." -ForegroundColor Green
