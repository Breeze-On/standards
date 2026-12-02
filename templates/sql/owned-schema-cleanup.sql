-- Owned-schema metadata-driven cleanup (template).
-- Dialect: Transact-SQL (Azure SQL / SQL Server)
-- Used as the prologue of every schema owner's consolidated sql/current_model.sql.
-- Replace the @OwnedSchemas inserts with the owner schema set. Do not list individual objects.
-- SSOT: decisions/ADR-031-schema-ownership-and-current-model-ssot.md · docs/database.md
--
-- Behavior:
--   1a. Drop foreign keys whose parent table is in an owned schema.
--   1b. Drop inbound foreign keys from non-owned schemas that reference owned tables
--       (heals obsolete cross-owner hard FKs so owned tables can drop).
--   2. Drop modules (procs, views, functions, triggers, synonyms) in owned schemas.
--   3. Drop tables in owned schemas.
--   4. Drop user-defined types and sequences in owned schemas when present.
-- Step 1b is the only intentional cross-schema mutation (DROP CONSTRAINT only).

SET NOCOUNT ON;
GO

DECLARE @OwnedSchemas TABLE ([SchemaName] SYSNAME NOT NULL PRIMARY KEY);
-- OWNER_SCHEMAS_PLACEHOLDER
-- Example:
-- INSERT INTO @OwnedSchemas ([SchemaName]) VALUES (N'Identity'), (N'Security'), (N'System');

DECLARE @sql NVARCHAR(MAX);

-- 1a) Foreign keys whose parent table is in an owned schema.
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

-- 1b) Inbound FKs from non-owned schemas referencing owned tables.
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

-- 2) Non-table modules in owned schemas.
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

-- 3) Tables in owned schemas.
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

-- 4) Sequences in owned schemas.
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

-- 5) User-defined types in owned schemas.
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
