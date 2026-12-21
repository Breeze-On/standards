<!-- Classification: AA; Scope: platform; Domain: Security; Capability: SqlAccessSecrets -->
# Architecture — Security

Owner: Architecture

Current-state security posture for implemented Breeze On applications.

## EAC application authentication (end users)

End-user authentication is a **BreezeOn platform capability**. SSOT:

**[Identity & Authentication](identity-and-authentication/README.md)** · Customer cutover: **[Customer Onboarding Master Flow](../runbooks/customer-onboarding-master-flow.md)**

| | |
| --- | --- |
| Mechanism | Microsoft Entra ID OIDC Authorization Code Flow + cookie session |
| Framework owner | **Current:** breezeon-system-shared-ui (`BreezeOn.UI`). **Approved target:** `BreezeOn.Runtime` ([ADR-036](../decisions/ADR-036-shared-runtime-repository-ownership.md)); not migrated in Topic 1 |
| First product host | EAC (`breezeon-system-admin-eac`) |
| User store | Platform `Identity.Users` / `UsersLogins` / `Tenants` / `UserPhotos` in the **customer** database (not AspNet Identity) |
| Directory sync | App-only Microsoft Graph `User.Read.All` on the shared App Registration; manual Sync Now ([directory-synchronization-standard.md](identity-and-authentication/directory-synchronization-standard.md), [ADR-013](../decisions/ADR-013-microsoft-graph-directory-synchronization.md)) |
| Session policy | [session-management-standard.md](identity-and-authentication/session-management-standard.md) |

Do not document auth as EAC-only. Products in a customer-environment share **one** App Registration and the customer Identity directory ([cloud-architecture.md](identity-and-authentication/cloud-architecture.md)); that is **not** cross-app application-cookie SSO (each product keeps its own host-only cookie). Application-cookie / navigation SSO productization beyond shared library reuse and Entra-level silent re-auth is not shipped — see [future-roadmap.md](identity-and-authentication/future-roadmap.md).

## Authorization (current)

SSOT: **[Authorization](authorization/README.md)** · [ADR-014](../decisions/ADR-014-platform-authorization.md).

- Product hosts require authenticated users for application routes (shared framework + `BoAuthorizeRouteView`).
- Platform **Security Groups** (`Security.Groups` / `GroupsMembers`) and code-based page security via **`IBoAuthorizationService`**.
- Entra directory group / app-role mapping into BreezeOn groups is **not** shipped (future roadmap).

## Local SQL access

| Principal | How |
| --- | --- |
| Developer / app (Development) | SQL authentication (`sa`) against `localhost,1433` / `BreezeOnLocal` |
| Password source | Gitignored `.env` (`MSSQL_SA_PASSWORD`) and/or User Secrets `LocalSql:SaPassword` |

Local SQL passwords must never be committed or used against Azure SQL. See [local-database.md](../docs/local-database.md).

## Azure SQL access (DEV)

| Principal | How |
| --- | --- |
| Operators (e.g. Entra admin) | Microsoft Entra / Azure CLI token; used for scripts and optional Entra Default overrides |
| App Service `breezeon-system-admin-eac-dev` | System-assigned Managed Identity mapped as SQL user `breezeon-system-admin-eac-dev`, member of custom role **`breezeon_app`** |

Connection strings do not embed SQL passwords for the hosted app. Do not commit production secrets.

### Connection string name

| Setting | Value |
| --- | --- |
| Config key | **`SQLAzureConnection`** (`ConnectionStrings:SQLAzureConnection`) |
| App Service | Environment variables → **Connection strings** → name `SQLAzureConnection`, type SQLAzure |
| Hosted value shape | `Server=tcp:<sql-server>.database.windows.net,1433;Initial Catalog=<database>;Authentication=Active Directory Managed Identity;Encrypt=True;TrustServerCertificate=False;` |
| Repo | Empty in `appsettings.json`; local Docker value in `appsettings.Development.json` under the same key |
| App package (SqlClient 7+) | **`Microsoft.Data.SqlClient.Extensions.Azure`** (same major/minor as `Microsoft.Data.SqlClient`) plus register `ActiveDirectoryAuthenticationProvider` before any SQL open (including EF `Database.Migrate()`). **Current:** each data-owning host registers this. **Approved target:** `BreezeOn.Runtime` in Topic 4. Core SqlClient 7 no longer ships Entra/MI providers; without the extension, App Service startup crashes with `Cannot find an authentication provider for 'ActiveDirectoryManagedIdentity'`. |
| SQL / MI warmup | SHARED-UI `AddBreezeOnSqlIdentityConnection` registers background Identity connection warmup so interactive `/signin-oidc` does not pay cold first-open / MI latency. [authentication-standard.md](identity-and-authentication/authentication-standard.md) § SQL / Managed Identity connection warmup |

Deploy procedure: [hosted-deployment.md](../docs/hosted-deployment.md) § Hosted database connection.

### Grant App Service Managed Identity (SQL)

Run as an Azure SQL Entra admin against the **target database**. SQL user name must match the App Service name. Template: [`templates/azure-sql/grant-app-service-mi.sql`](../templates/azure-sql/grant-app-service-mi.sql).

Permission model (template [`grant-app-service-mi.sql`](../templates/azure-sql/grant-app-service-mi.sql)):

- Custom role **`breezeon_app`** (do not customize built-in roles).
- `breezeon_app` is a member of `db_datareader`, `db_datawriter`, `db_ddladmin`.
- Database-level `GRANT EXECUTE TO [breezeon_app]` (all schemas; fixed DB roles do not include execute).
- Each App Service MI user is added only to `breezeon_app`.

## Secrets and local data

- Do not commit credentials or production secrets (including `.env`).
- App Service stores **`SQLAzureConnection`** as a connection string setting (Managed Identity auth).
- End-user auth ordinary configuration: hosted `AUTHENTICATION__AUTHORITY` / `CLIENTID` and consuming-host `KEYVAULT__URI` in App Service settings. Hosted client secret: CE Key Vault `ce-authentication-clientsecret` created by infrastructure provisioning (V1 ENSURE today; V2 GENERATE when implemented — [ADR-038](../decisions/ADR-038-infrastructure-v2-provisioning-operations.md)) and retrieved by `BreezeOn.Runtime` ([ADR-037](../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md), [configuration-standard.md](identity-and-authentication/configuration-standard.md)). Local secrets remain User Secrets ([local-development-standard.md](identity-and-authentication/local-development-standard.md)). Until Topic 3, current SHARED-UI hosts still bind `AUTHENTICATION__CLIENTSECRET`.
- Local Development defaults to Docker SQL with password substitution (`__FROM_ENV__` → `LocalSql:SaPassword` or `MSSQL_SA_PASSWORD`).

## Scope note

Organization-wide **dependency and vulnerability governance** lives in [`docs/security-governance.md`](../docs/security-governance.md). Do not confuse that governance standard with this architecture document or with Identity & Authentication.
