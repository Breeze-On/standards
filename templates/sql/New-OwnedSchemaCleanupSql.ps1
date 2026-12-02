# Generates metadata-driven owned-schema cleanup T-SQL for current_model consolidation.
# SSOT template body: templates/sql/owned-schema-cleanup.sql · ADR-031
function New-OwnedSchemaCleanupSql {
    param(
        [Parameter(Mandatory = $true)][string[]]$SchemaNames
    )

    if ($null -eq $SchemaNames -or $SchemaNames.Count -eq 0) {
        Write-Error "New-OwnedSchemaCleanupSql requires at least one schema name."
    }

    $inserts = foreach ($name in $SchemaNames) {
        if ([string]::IsNullOrWhiteSpace($name)) { continue }
        "INSERT INTO @OwnedSchemas ([SchemaName]) VALUES (N'$($name.Replace("'", "''"))');"
    }

    return @"
-- Owned-schema metadata-driven cleanup
-- Schemas: $($SchemaNames -join ', ')
-- SSOT: STANDARDS templates/sql/owned-schema-cleanup.sql · ADR-031
-- Drops FKs on owned tables AND obsolete inbound FKs from other schemas that reference owned tables
-- (required so owned tables can drop when a prior version still had cross-owner hard FKs).
SET NOCOUNT ON;
GO

DECLARE @OwnedSchemas TABLE ([SchemaName] SYSNAME NOT NULL PRIMARY KEY);
$($inserts -join [Environment]::NewLine)

DECLARE @sql NVARCHAR(MAX);

-- 1a) FKs whose parent table is in an owned schema.
DECLARE fk_owned_cursor CURSOR LOCAL FAST_FORWARD FOR
SELECT
    N'ALTER TABLE '
        + QUOTENAME(OBJECT_SCHEMA_NAME(fk.parent_object_id))
        + N'.'
        + QUOTENAME(OBJECT_NAME(fk.parent_object_id))
        + N' DROP CONSTRAINT '
        + QUOTENAME(fk.name)
FROM sys.foreign_keys AS fk
INNER JOIN @OwnedSchemas AS osParent
    ON osParent.SchemaName = OBJECT_SCHEMA_NAME(fk.parent_object_id);

OPEN fk_owned_cursor;
FETCH NEXT FROM fk_owned_cursor INTO @sql;
WHILE @@FETCH_STATUS = 0
BEGIN
    EXEC sys.sp_executesql @sql;
    FETCH NEXT FROM fk_owned_cursor INTO @sql;
END
CLOSE fk_owned_cursor;
DEALLOCATE fk_owned_cursor;

-- 1b) Inbound FKs from non-owned schemas that reference owned tables (obsolete cross-owner hard FKs).
DECLARE fk_inbound_cursor CURSOR LOCAL FAST_FORWARD FOR
SELECT
    N'ALTER TABLE '
        + QUOTENAME(OBJECT_SCHEMA_NAME(fk.parent_object_id))
        + N'.'
        + QUOTENAME(OBJECT_NAME(fk.parent_object_id))
        + N' DROP CONSTRAINT '
        + QUOTENAME(fk.name)
FROM sys.foreign_keys AS fk
INNER JOIN @OwnedSchemas AS osRef
    ON osRef.SchemaName = OBJECT_SCHEMA_NAME(fk.referenced_object_id)
WHERE OBJECT_SCHEMA_NAME(fk.parent_object_id) NOT IN (SELECT SchemaName FROM @OwnedSchemas);

OPEN fk_inbound_cursor;
FETCH NEXT FROM fk_inbound_cursor INTO @sql;
WHILE @@FETCH_STATUS = 0
BEGIN
    EXEC sys.sp_executesql @sql;
    FETCH NEXT FROM fk_inbound_cursor INTO @sql;
END
CLOSE fk_inbound_cursor;
DEALLOCATE fk_inbound_cursor;

DECLARE mod_cursor CURSOR LOCAL FAST_FORWARD FOR
SELECT
    N'DROP '
        + CASE o.type
            WHEN 'P'  THEN N'PROCEDURE'
            WHEN 'PC' THEN N'PROCEDURE'
            WHEN 'V'  THEN N'VIEW'
            WHEN 'FN' THEN N'FUNCTION'
            WHEN 'IF' THEN N'FUNCTION'
            WHEN 'TF' THEN N'FUNCTION'
            WHEN 'FS' THEN N'FUNCTION'
            WHEN 'FT' THEN N'FUNCTION'
            WHEN 'TR' THEN N'TRIGGER'
            WHEN 'SN' THEN N'SYNONYM'
            ELSE NULL
          END
        + N' '
        + QUOTENAME(s.name)
        + N'.'
        + QUOTENAME(o.name)
FROM sys.objects AS o
INNER JOIN sys.schemas AS s ON s.schema_id = o.schema_id
INNER JOIN @OwnedSchemas AS os ON os.SchemaName = s.name
WHERE o.type IN ('P', 'PC', 'V', 'FN', 'IF', 'TF', 'FS', 'FT', 'TR', 'SN')
  AND o.is_ms_shipped = 0;

OPEN mod_cursor;
FETCH NEXT FROM mod_cursor INTO @sql;
WHILE @@FETCH_STATUS = 0
BEGIN
    IF @sql IS NOT NULL
        EXEC sys.sp_executesql @sql;
    FETCH NEXT FROM mod_cursor INTO @sql;
END
CLOSE mod_cursor;
DEALLOCATE mod_cursor;

DECLARE tbl_cursor CURSOR LOCAL FAST_FORWARD FOR
SELECT
    N'DROP TABLE '
        + QUOTENAME(s.name)
        + N'.'
        + QUOTENAME(t.name)
FROM sys.tables AS t
INNER JOIN sys.schemas AS s ON s.schema_id = t.schema_id
INNER JOIN @OwnedSchemas AS os ON os.SchemaName = s.name;

OPEN tbl_cursor;
FETCH NEXT FROM tbl_cursor INTO @sql;
WHILE @@FETCH_STATUS = 0
BEGIN
    EXEC sys.sp_executesql @sql;
    FETCH NEXT FROM tbl_cursor INTO @sql;
END
CLOSE tbl_cursor;
DEALLOCATE tbl_cursor;

DECLARE seq_cursor CURSOR LOCAL FAST_FORWARD FOR
SELECT
    N'DROP SEQUENCE '
        + QUOTENAME(s.name)
        + N'.'
        + QUOTENAME(seq.name)
FROM sys.sequences AS seq
INNER JOIN sys.schemas AS s ON s.schema_id = seq.schema_id
INNER JOIN @OwnedSchemas AS os ON os.SchemaName = s.name;

OPEN seq_cursor;
FETCH NEXT FROM seq_cursor INTO @sql;
WHILE @@FETCH_STATUS = 0
BEGIN
    EXEC sys.sp_executesql @sql;
    FETCH NEXT FROM seq_cursor INTO @sql;
END
CLOSE seq_cursor;
DEALLOCATE seq_cursor;

DECLARE typ_cursor CURSOR LOCAL FAST_FORWARD FOR
SELECT
    N'DROP TYPE '
        + QUOTENAME(s.name)
        + N'.'
        + QUOTENAME(t.name)
FROM sys.types AS t
INNER JOIN sys.schemas AS s ON s.schema_id = t.schema_id
INNER JOIN @OwnedSchemas AS os ON os.SchemaName = s.name
WHERE t.is_user_defined = 1
  AND t.is_table_type = 0;

OPEN typ_cursor;
FETCH NEXT FROM typ_cursor INTO @sql;
WHILE @@FETCH_STATUS = 0
BEGIN
    EXEC sys.sp_executesql @sql;
    FETCH NEXT FROM typ_cursor INTO @sql;
END
CLOSE typ_cursor;
DEALLOCATE typ_cursor;
GO
"@
}
