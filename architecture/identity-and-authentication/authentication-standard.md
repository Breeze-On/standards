<!-- Classification: AA; Scope: platform; Domain: Security; Capability: Authentication -->
# Authentication standard

Owner: Architecture

## Protocol and session

| Item | Standard |
| --- | --- |
| Identity provider | Microsoft Entra ID |
| Protocol | OpenID Connect (OIDC) |
| Flow | Authorization Code Flow |
| Application session | Cookie authentication (Blazor Interactive Server — [ADR-002](../../decisions/ADR-002-blazor-interactive-server.md)) |
| Cookie / session policy | [session-management-standard.md](session-management-standard.md) ([ADR-012](../../decisions/ADR-012-cookie-session-management.md)) |
| Interactive packages | `Microsoft.AspNetCore.Authentication.OpenIdConnect` + Cookies in breezeon-system-shared-ui |
| Not used (interactive path) | Microsoft.Identity.Web; ASP.NET Core Identity / `AspNet*` user store |
| App-only Graph | Same App Registration client credentials for directory sync and login-time profile photo ([ADR-013](../../decisions/ADR-013-microsoft-graph-directory-synchronization.md)); does **not** replace cookie login |

## Ownership

- **Current implementation:** **breezeon-system-shared-ui** owns the authentication framework: OIDC registration helpers, cookie/session policy (including mid-session `IBoIdentitySessionGate`), middleware/endpoint helpers, current-user/claims helpers, login/logout, profile menu sign-out integration, the default Identity directory SQL writer, tenant discovery, directory synchronizer, and login-time profile photo refresh.
- **Approved target:** authentication/OIDC host services, backend Identity SQL, Graph, and related diagnostics move to **`BreezeOn.Runtime`** ([ADR-036](../../decisions/ADR-036-shared-runtime-repository-ownership.md) · [ownership matrix](../shared-runtime/ownership-matrix.md)). Not migrated in Topic 1. Login/logout **navigation** and profile-menu presentation stay SHARED-UI.
- **Product applications** call the shared registration helpers and supply a database connection factory to the **customer** database. They must **not** independently redesign OIDC, cookies, Identity upsert, or Graph sync logic.

## Successful login behaviour

1. Validate the OIDC ID token for the configured App Registration (ASP.NET Core OpenIdConnect middleware; do not disable built-in validation).
2. Extract claims: `oid`, `tid`, `upn` / `preferred_username` (when available), `email`, `name`, `given_name`, `family_name`.
3. Locate or create `Identity.Users` by `(TenantId, ExternalObjectId)`.
4. If `Identity.Users.IsEnabled = 0`, **fail sign-in** (no application cookie). Do not write a successful login history row or update `LastLoginUtc`.
5. When enabled: update informational attributes and `LastLoginUtc`; insert `Identity.UsersLogins` (successful).
6. Upsert `Identity.Tenants` for claim `tid` (**discover only** — do not set `IsSyncEnabled`).
7. Establish the authenticated cookie session per [session-management-standard.md](session-management-standard.md). Cookie issuance and the `/signin-oidc` redirect must **not** wait on Microsoft Graph.
8. Best-effort refresh of `Identity.UserPhotos` via Microsoft Graph runs **after** authentication completes (non-blocking / post-authentication). Failure must **never** fail or delay sign-in; keep any existing photo. Missing photos (e.g. Graph HTTP 404) must not impact login performance.

## Authentication flow diagnostics (Shared-UI)

SHARED-UI emits **diagnostic-only** structured logs for the interactive login pipeline (category `BreezeOn.UI.Authentication.AuthFlow`):

- `AuthFlowCheckpoint` — last-known stage for hang localization
- `AuthFlowStageStart` / `AuthFlowStageEnd` — per-stage duration and outcome (`Success` / `Failed` / `Cancelled` / `Timeout`)
- `AuthFlowComplete` — single summary with `CorrelationId`, `UserGUID`, `TenantId`, stage durations (including login SQL sub-stages `LoginSqlOpenMs` / `LoginSqlBeginTxMs` / `LoginSqlUpsertMs` / `LoginSqlCommitMs`), `GraphPhotoBackground`, `Success`

`UserLoginUpdate` is exclusively `IBoIdentityDirectory.RecordSuccessfulLoginAsync` (SQL Identity upsert). Sub-stages:

| Stage | What it measures |
| --- | --- |
| `IdentitySqlConnectionOpen` | `SqlConnection.OpenAsync` (hosted: includes Entra Managed Identity token acquisition when the connection string uses `Authentication=Active Directory Managed Identity`) |
| `IdentitySqlBeginTransaction` | `BeginTransactionAsync` |
| `IdentitySqlLoginUpsert` | `Identity.Users` / `Identity.UsersLogins` upsert `ExecuteReaderAsync` |
| `IdentitySqlCommit` | `CommitAsync` |
| `IdentitySqlTenantUpsert` | `EnsureTenantAsync` execute (connection open is a second `IdentitySqlConnectionOpen`) |

Login-path SQL sub-durations are snapshotted into `AuthFlowComplete` before `TenantResolution` opens a second connection. No Graph, role resolution, or profile-photo work runs inside `UserLoginUpdate` (photo refresh is post-auth background).

Correlation id is created at `/Account/Login` (or first OIDC redirect) and carried through `/signin-oidc` via authentication properties. Graph / Azure Identity calls during post-auth photo refresh reuse the same correlation via ambient context. Diagnostics must not change authentication behavior, retries, or timeouts.

## Ongoing session validation

After the cookie is issued, `OnValidatePrincipal` continues to enforce absolute lifetime and **`IBoIdentitySessionGate`** (SHARED-UI). A disabled or missing `Identity.Users` row ends the application session; the gate result is **Page Scope** (no process TTL) — [cache-governance.md](../session-and-cache/cache-governance.md) § Architecture Validation Outcomes. Login path does not mutate `IsEnabled`; directory sync / operators own enablement. Details: [session-management-standard.md](session-management-standard.md), [ADR-012](../../decisions/ADR-012-cookie-session-management.md).

## Logout

Clear the application cookie and redirect to Entra end-session (`signout-callback-oidc`). Wire through `BoProfileMenu`. Local application logout and Entra sign-out are distinct — see session standard.

Logout clears BreezeOn **Session State** for that host flow. Logout does **not** clear **User Preferences** (e.g. theme / culture / timezone preference cookies). Runtime placement: [browser-runtime-behavior.md](../session-and-cache/browser-runtime-behavior.md) · [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md).

## Persistence seam

- `IBoIdentityDirectory` + default `SqlIdentityDirectory` in breezeon-system-shared-ui (login upsert / tenant discovery).
- `IBoIdentitySessionGate` + default `SqlIdentitySessionGate` for mid-session validity (Valid/Invalid only; not directory write APIs).
- Host registers `IBoIdentityConnectionFactory` (connection to the **customer** database where `Identity.*` physically lives, shared by all products in that customer-environment).
- No product `DbContext` or repository types inside SHARED-UI.
- Directory sync, session gate, and photo services also use the same connection factory and authentication options.

## SQL / Managed Identity connection warmup (platform standard)

Hosted apps that register `AddBreezeOnSqlIdentityConnection` (SHARED-UI) **must** warm the Identity `SQLAzureConnection` path at process start so the first interactive `/signin-oidc` does not pay cold `SqlConnection.OpenAsync` / Entra Managed Identity latency inside `UserLoginUpdate` (`LoginSqlOpenMs`).

| Rule | Requirement |
| --- | --- |
| Mechanism | SHARED-UI background hosted service registered by `AddBreezeOnSqlIdentityConnection` — open then dispose one connection via `IBoIdentityConnectionFactory` |
| Host code | No product-specific warmup; registering the platform SQL Identity connection is sufficient |
| Startup | Warmup runs in the background; host startup must **not** await the multi-second open |
| Failure | Log and continue — never fail App Service / process start |
| Auth pipeline | Unchanged — no Identity upsert, Graph photo, or OIDC event changes |
| Diagnostics | Category `BreezeOn.UI.Authentication.SqlMiWarmup` (`SqlMiWarmupStarted` / `SqlMiWarmupSucceeded` / `SqlMiWarmupFailed` / `SqlMiWarmupCancelled` + `DurationMs`). Keep AuthFlow `LoginSql*Ms` telemetry |

Hosted connection string + MI provider registration remain required per [hosted-deployment.md](../../docs/hosted-deployment.md) and [architecture/security.md](../security.md).

### SQL / Managed Identity token diagnostics

Data-owning hosts register SqlClient Entra providers via SHARED-UI `BoDiagnosticSqlAuthenticationProvider` wrapping `ActiveDirectoryAuthenticationProvider` (diagnostic only; delegates unchanged). Logger category `BreezeOn.UI.Authentication.SqlMiToken`:

- `SqlMiTokenAcquireStart` / `SqlMiTokenAcquireSucceeded` / `SqlMiTokenAcquireFailed`
- Failure fields: `StartUtc`, `EndUtc`, `DurationMs`, `FailureKind`, `ConnectionTimeoutSeconds`, `OpenAsyncCancellationSignaled`, exception / inner / deepest types and messages, `ExceptionChain`
- `FailureKind`: `Timeout` · `Cancellation` · `ManagedIdentityUnavailable` · `IdentityEndpointUnavailable` · `AuthenticationFailure` · `SqlLoginFailure` · `Unknown`

Identity SQL opens also publish `SqlMiConnectionOpenFailed` on the same category when `OpenAsync` throws (includes whether the caller cancellation token was signaled).

## Related

- [Customer authentication onboarding](../../runbooks/customer-onboarding-authentication.md)
- [Session management standard](session-management-standard.md)
- [Identity schema standard](identity-schema-standard.md)
- [Directory synchronization standard](directory-synchronization-standard.md)
- [ADR-009](../../decisions/ADR-009-entra-oidc-cookie-authentication.md)
- [ADR-012](../../decisions/ADR-012-cookie-session-management.md)
- [ADR-013](../../decisions/ADR-013-microsoft-graph-directory-synchronization.md)
