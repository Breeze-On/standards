<!-- Classification: OPS; Scope: platform; Domain: Operations; Capability: Troubleshooting -->
# Post-MFA `/signin-oidc` delayed before app loads

Owner: Operations

| Field | Value |
| --- | --- |
| **Title** | Post-MFA `/signin-oidc` delayed before app loads |
| **Status** | Active |
| **Related root causes** | [Identity SQL connection open blocks `/signin-oidc`](../root-causes/identity-sql-connection-open-blocks-signin-oidc.md) |

## What users / operators observe

- After MFA completes, the browser remains on the Microsoft login / KMSI redirect flow for approximately 5–10+ seconds.
- The product application host is already running (not a cold App Service start).
- The application eventually finishes loading; sign-in does succeed.

## Distinguishing signals

- AuthFlow category `BreezeOn.UI.Authentication.AuthFlow` shows `UserLoginUpdate` dominating `OnTokenValidated` / total AuthFlow duration.
- With login SQL sub-stages deployed: `LoginSqlOpenMs` ≈ `LoginMs`, while upsert/commit and the second Identity open in `TenantResolution` remain small.
- Profile photo Graph refresh is scheduled post-authentication (`GraphPhotoBackground`) and must not block cookie issuance when diagnostics are correct.

## Diagnostic Workflow

1. Confirm AuthFlow logs for the slow login (`CorrelationId`). If `UserLoginUpdate` is not the dominant duration, this symptom class does not apply — investigate the slow stage instead.
2. Read `AuthFlowComplete` fields `LoginSqlOpenMs`, `LoginSqlBeginTxMs`, `LoginSqlUpsertMs`, `LoginSqlCommitMs` (SHARED-UI AuthFlow sub-stages). These partition `UserLoginUpdate`.
3. If `LoginSqlOpenMs` ≈ `LoginMs` → [Identity SQL connection open blocks `/signin-oidc`](../root-causes/identity-sql-connection-open-blocks-signin-oidc.md). Confirm SHARED-UI SQL/MI warmup ran (`SqlMiWarmupSucceeded` before login). Capture whether a second `IdentitySqlConnectionOpen` during `TenantResolution` is fast on the same request.
4. If `LoginSqlUpsertMs` ≈ `LoginMs` → delay is the `Identity.Users` / `Identity.UsersLogins` upsert (including `UPDLOCK, HOLDLOCK`). Capture Azure SQL wait stats / blocking for that session (no evidence-qualified RC yet).
5. If sub-stage fields are absent → SHARED-UI build predates login SQL sub-stage diagnostics; deploy current SHARED-UI and re-measure before selecting a root cause.
6. Continue until evidence selects a root cause or new evidence is required.

## Candidate root causes

- [Identity SQL connection open blocks `/signin-oidc`](../root-causes/identity-sql-connection-open-blocks-signin-oidc.md)

## What this is not

- [Provider login succeeds but app session is missing](provider-login-succeeds-app-session-missing.md) — cookie never established / challenge loop, not a multi-second successful callback.
- Cold App Service / process startup delay before any AuthFlow stages run.

## Known Limitations

- Sub-stage fields appear only after SHARED-UI containing login SQL diagnostics is referenced by the product host.
- Local Development SQL (`User Id=sa`) does not exercise hosted Managed Identity open latency.

## Related standards

- [authentication-standard.md](../../../architecture/identity-and-authentication/authentication-standard.md) — AuthFlow diagnostics and login SQL sub-stages
- [hosted-deployment.md](../../hosted-deployment.md) — `SQLAzureConnection` + Managed Identity
- [architecture/security.md](../../../architecture/security.md) — App Service MI → Azure SQL
