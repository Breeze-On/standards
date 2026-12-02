#Requires -Version 5.1
<#
.SYNOPSIS
  Mandatory current_model idempotency harness (ADR-031).

  Test 1: apply current_model.sql on empty/parent-prepared DB
  Test 2: apply again
  Test 3: apply a third time
  Test 4: assert expected objects exist

.PARAMETER SqlFile
  Path to the owner's committed sql/current_model.sql

.PARAMETER ExpectedObjects
  Array of @{ Schema = '...'; Name = '...'; Type = 'U'|'P'|... }

.PARAMETER Database
  Target database name (default BreezeOnLocal)

.PARAMETER Container
  Docker SQL container name (default breezeon-sql-local)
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

if (-not (Test-Path -LiteralPath $SqlFile)) {
    Write-Error "Missing SQL file: $SqlFile"
}
if ($ApplyCount -lt 1) {
    Write-Error "ApplyCount must be >= 1"
}

function Invoke-SqlFileInContainer {
    param(
        [Parameter(Mandatory = $true)][string]$LocalSqlPath,
        [Parameter(Mandatory = $true)][string]$DisplayName
    )

    $remoteName = [System.IO.Path]::GetFileName($LocalSqlPath)
    $remote = "/tmp/$remoteName"
    Write-Host "Applying ($DisplayName): $LocalSqlPath"
    docker cp $LocalSqlPath "${Container}:${remote}" | Out-Null
    if ($LASTEXITCODE -ne 0) { Write-Error "Failed to copy $DisplayName into container." }
    $sqlOut = docker exec $Container /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P "$SaPassword" -C -b -f 65001 -d $Database -i $remote 2>&1
    if ($LASTEXITCODE -ne 0) {
        if ($sqlOut) { Write-Host ($sqlOut | Out-String) }
        Write-Error "Failed applying $DisplayName."
    }
}

for ($i = 1; $i -le $ApplyCount; $i++) {
    Invoke-SqlFileInContainer -LocalSqlPath $SqlFile -DisplayName ("apply-$i")
}

$checks = New-Object System.Collections.Generic.List[string]
foreach ($obj in $ExpectedObjects) {
    $schema = [string]$obj.Schema
    $name = [string]$obj.Name
    $type = [string]$obj.Type
    $qualified = "[$schema].[$name]"
    $msg = "Missing expected object {0} ({1}) after triple current_model apply." -f $qualified, $type
    $msgSql = $msg.Replace("'", "''")
    $checks.Add(("IF OBJECT_ID(N'{0}', N'{1}') IS NULL BEGIN RAISERROR(N'{2}', 16, 1); END;" -f $qualified, $type, $msgSql))
}

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("current-model-assert-" + [Guid]::NewGuid().ToString("N") + ".sql")
try {
    [System.IO.File]::WriteAllText($tmp, (($checks -join "`r`n") + "`r`n"), (New-Object System.Text.UTF8Encoding $true))
    Invoke-SqlFileInContainer -LocalSqlPath $tmp -DisplayName "schema-assert"
}
finally {
    Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
}

Write-Host "Idempotency harness passed ($ApplyCount applies + schema assert)." -ForegroundColor Green
