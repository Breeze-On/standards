-- =============================================================================
-- Local / test ONLY — platform Smoke Test User for UI Smoke Layer 1
-- =============================================================================
-- Canonical copy applied by EAC local seed:
--   breezeon-system-admin-eac/sql/seed/UpsertSmokeTestUser.sql
-- Keep values aligned with SHARED-UI BoSmokeTestUserDefaults.
-- NEVER apply from hosted DEV / UAT / PRD deployment pipelines.
-- =============================================================================

DECLARE @Now DATETIME2 = SYSUTCDATETIME();
DECLARE @Actor NVARCHAR(600) = N'SMOKE-TEST-SEED';

DECLARE @SmokeTenantId UNIQUEIDENTIFIER = '00000000-0000-0000-0000-0000000000b1';
DECLARE @SmokeObjectId UNIQUEIDENTIFIER = '00000000-0000-0000-0000-0000000000a1';
DECLARE @SmokeUserGuid UNIQUEIDENTIFIER = '00000000-0000-0000-0000-0000000000c1';
DECLARE @SmokeUpn NVARCHAR(320) = N'smoke.test@breezeon.local';
DECLARE @SmokeDisplayName NVARCHAR(256) = N'BreezeOn Smoke Test';

IF NOT EXISTS (SELECT 1 FROM [Identity].[Tenants] WHERE [TenantId] = @SmokeTenantId)
BEGIN
    INSERT INTO [Identity].[Tenants]
    (
        [TenantId],
        [DisplayName],
        [IsSyncEnabled],
        [DiscoveredUtc]
    )
    VALUES
    (
        @SmokeTenantId,
        N'BreezeOn Smoke Test Tenant',
        0,
        @Now
    );
END

IF EXISTS (
    SELECT 1
    FROM [Identity].[Users]
    WHERE [UserGUID] = @SmokeUserGuid
       OR ([TenantId] = @SmokeTenantId AND [ExternalObjectId] = @SmokeObjectId)
)
BEGIN
    UPDATE [Identity].[Users]
    SET
        [UserGUID] = @SmokeUserGuid,
        [TenantId] = @SmokeTenantId,
        [ExternalObjectId] = @SmokeObjectId,
        [UserPrincipalName] = @SmokeUpn,
        [Email] = @SmokeUpn,
        [DisplayName] = @SmokeDisplayName,
        [IsEnabled] = 1,
        [LastSyncUtc] = @Now
    WHERE [UserGUID] = @SmokeUserGuid
       OR ([TenantId] = @SmokeTenantId AND [ExternalObjectId] = @SmokeObjectId);
END
ELSE
BEGIN
    INSERT INTO [Identity].[Users]
    (
        [UserGUID],
        [TenantId],
        [ExternalObjectId],
        [UserPrincipalName],
        [Email],
        [DisplayName],
        [IsEnabled],
        [LastSyncUtc]
    )
    VALUES
    (
        @SmokeUserGuid,
        @SmokeTenantId,
        @SmokeObjectId,
        @SmokeUpn,
        @SmokeUpn,
        @SmokeDisplayName,
        1,
        @Now
    );
END

IF NOT EXISTS (SELECT 1 FROM [Security].[Groups] WHERE [Code] = N'GLOBAL-SYSTEM-ADMINISTRATORS')
BEGIN
    INSERT INTO [Security].[Groups]
    (
        [Code],
        [Name],
        [Description],
        [Metadata],
        [IsManuallyCreated],
        [CreatedBy],
        [CreatedDate],
        [LastUpdatedBy],
        [LastUpdatedDate]
    )
    VALUES
    (
        N'GLOBAL-SYSTEM-ADMINISTRATORS',
        N'Global System Administrators',
        N'Platform administrators for BreezeOn customer-environment administration surfaces.',
        NULL,
        0,
        @Actor,
        @Now,
        @Actor,
        @Now
    );
END

DECLARE @GroupGUID UNIQUEIDENTIFIER =
(
    SELECT [GroupGUID]
    FROM [Security].[Groups]
    WHERE [Code] = N'GLOBAL-SYSTEM-ADMINISTRATORS'
);

IF @GroupGUID IS NOT NULL
   AND NOT EXISTS (
        SELECT 1
        FROM [Security].[GroupsMembers]
        WHERE [GroupGUID] = @GroupGUID AND [UserGUID] = @SmokeUserGuid
   )
BEGIN
    INSERT INTO [Security].[GroupsMembers]
    (
        [GroupGUID],
        [UserGUID],
        [CreatedBy],
        [CreatedDate],
        [LastUpdatedBy],
        [LastUpdatedDate]
    )
    VALUES
    (
        @GroupGUID,
        @SmokeUserGuid,
        @Actor,
        @Now,
        @Actor,
        @Now
    );
END
GO
