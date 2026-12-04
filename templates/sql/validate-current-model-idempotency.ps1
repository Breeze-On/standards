#Requires -Version 5.1
<#
.SYNOPSIS
  Compatibility wrapper — prefer Test-SchemaRebuild.ps1 (Layer 3).
#>
param(
    [Parameter(Mandatory = $true)][string]$SqlFile,
    [Parameter(Mandatory = $true)][hashtable[]]$ExpectedObjects,
    [Parameter(Mandatory = $true)][string]$SaPassword,
    [string]$Database = "BreezeOnLocal",
    [string]$Container = "breezeon-sql-local",
    [int]$ApplyCount = 3
)

$ErrorActionPreference = "Stop"
& (Join-Path $PSScriptRoot "Test-SchemaRebuild.ps1") `
    -SqlFile $SqlFile `
    -ExpectedObjects $ExpectedObjects `
    -SaPassword $SaPassword `
    -Database $Database `
    -Container $Container `
    -ApplyCount $ApplyCount
