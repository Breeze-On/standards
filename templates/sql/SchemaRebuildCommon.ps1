#Requires -Version 5.1
<#
.SYNOPSIS
  Shared helpers for Schema Rebuild governance (Layers 1–3).
  STANDARDS SSOT — consumed by schema-owning repositories.
#>

function Resolve-StandardsSqlTemplatesRoot {
    param(
        [Parameter(Mandatory = $true)][string]$FromRepoRoot
    )

    $parent = Split-Path -Parent $FromRepoRoot
    foreach ($name in @("standards", "STANDARDS")) {
        $candidate = Join-Path $parent (Join-Path $name "templates\sql")
        if (Test-Path -LiteralPath $candidate) {
            return $candidate
        }
    }

    Write-Error "STANDARDS templates/sql not found as sibling of '$FromRepoRoot'. Clone Breeze-On/STANDARDS next to this repository."
}

function Assert-NoForbiddenAlternateRebuildScript {
    param(
        [Parameter(Mandatory = $true)][string]$RepoRoot
    )

    $forbidden = Join-Path $RepoRoot "sql\current-state.sql"
    if (Test-Path -LiteralPath $forbidden) {
        Write-Error "Forbidden alternate rebuild script exists: sql/current-state.sql. Remove it. The only authorized schema rebuild artifact is sql/current_model.sql."
    }
}

function Get-SchemaRebuildComparableText {
    param(
        [Parameter(Mandatory = $true)][string]$Path
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        Write-Error "Missing schema rebuild script: $Path"
    }

    $raw = Get-Content -LiteralPath $Path -Raw -Encoding UTF8
    if ($null -eq $raw) { $raw = "" }

    # Normalize line endings; drop legacy volatile "Generated: <timestamp>" header lines if present.
    $normalized = $raw -replace "`r`n", "`n" -replace "`r", "`n"
    $lines = $normalized -split "`n" | Where-Object {
        $_ -notmatch '^\s*\*\s*Generated:\s+'
    }
    return (($lines -join "`n").TrimEnd() + "`n")
}

function Compare-SchemaRebuildScripts {
    param(
        [Parameter(Mandatory = $true)][string]$ExpectedPath,
        [Parameter(Mandatory = $true)][string]$ActualPath,
        [string]$Remediation = "Run .\scripts\export-schema-rebuild.ps1 and commit sql/current_model.sql in the same change set."
    )

    $expected = Get-SchemaRebuildComparableText -Path $ExpectedPath
    $actual = Get-SchemaRebuildComparableText -Path $ActualPath

    if (-not [string]::Equals($expected, $actual, [StringComparison]::Ordinal)) {
        Write-Error @"
Rebuild script out of date: committed sql/current_model.sql does not match a deterministic regeneration from sql/current_model/ sources.

$Remediation
"@
    }
}

function Assert-SchemaRebuildSourceMarkers {
    param(
        [Parameter(Mandatory = $true)][string]$CommittedPath,
        [Parameter(Mandatory = $true)][string[]]$ScriptNames,
        [switch]$RequireOwnedSchemaCleanup
    )

    $committedRaw = Get-Content -LiteralPath $CommittedPath -Raw -Encoding UTF8
    if ($RequireOwnedSchemaCleanup) {
        if ($committedRaw -notlike "*BEGIN SOURCE: owned-schema-cleanup*") {
            Write-Error "Committed sql/current_model.sql missing owned-schema-cleanup prologue. Run .\scripts\export-schema-rebuild.ps1."
        }
    }

    foreach ($name in $ScriptNames) {
        if ([string]::IsNullOrWhiteSpace($name)) { continue }
        $marker = "BEGIN SOURCE: $name"
        if ($committedRaw -notlike "*$marker*") {
            Write-Error "Committed sql/current_model.sql missing source block for '$name'. Run .\scripts\export-schema-rebuild.ps1."
        }
    }
}
