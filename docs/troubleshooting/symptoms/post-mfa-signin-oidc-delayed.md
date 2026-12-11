<!-- Classification: OPS; Scope: platform; Domain: Operations; Capability: Troubleshooting -->
# Post-MFA `/signin-oidc` delayed before app loads

Owner: Operations

| Field | Value |
| --- | --- |
| **Title** | Post-MFA `/signin-oidc` delayed before app loads |
| **Status** | Active |
| **Related root causes** | *(none evidence-qualified yet)* |

## What users / operators observe

- After MFA completes, the browser remains on the Microsoft login / KMSI redirect flow for approximately 5–10+ seconds.
- The product application host is already running (not a cold App Service start).
- The application eventually finishes loading; sign-in does succeed.

## Distinguishing signals

- AuthFlow category `BreezeOn.UI.Authentication.AuthFlow` shows `UserLoginUpdate` dominating `OnTokenValidated` / total AuthFlow duration.
- Illustrative measured split (INV Dev, application already warm): AuthorizationCallbackReceived ~instant; TokenExchange ~400ms; TenantResolution ~169ms; UserLoginUpdate ~11.6s; OnTokenValidated ~12.4s; AuthFlowComplete ~13.8s.
- Profile photo Graph refresh is scheduled post-authentication (`GraphPhotoBackground`) and must not block cookie issuance when diagnostics are correct.

## Diagnostic Workflow

1. Confirm AuthFlow logs for the slow login (`CorrelationId`). If `UserLoginUpdate` is not the dominant duration, this symptom class does not apply — investigate the slow stage instead.
2. Read `AuthFlowComplete` fields `LoginSqlOpenMs`, `LoginSqlBeginTxMs`, `LoginSqlUpsertMs`, `LoginSqlCommitMs` (SHARED-UI AuthFlow sub-stages). These partition `UserLoginUpdate`.
3. If `LoginSqlOpenMs` ≈ `LoginMs` → delay is `SqlConnection.OpenAsync` (hosted connection strings using `Authentication=Active Directory Managed Identity` include Entra MI token acquisition inside open). Capture whether a second `IdentitySqlConnectionOpen` during `TenantResolution` is fast on the same request.
4. If `LoginSqlUpsertMs` ≈ `LoginMs` → delay is the `Identity.Users` / `Identity.UsersLogins` upsert (including `UPDLOCK, HOLDLOCK`). Capture Azure SQL wait stats / blocking for that session.
5. If sub-stage fields are absent → SHARED-UI build predates login SQL sub-stage diagnostics; deploy current SHARED-UI and re-measure before promoting a root cause.
6. Continue until evidence selects a root cause, a Known But Undiagnosed Branch is updated, or new evidence is required.

## Candidate root causes

*(empty — no evidence-qualified root-cause article yet)*

## What this is not

- [Provider login succeeds but app session is missing](provider-login-succeeds-app-session-missing.md) — cookie never established / challenge loop, not a multi-second successful callback.
- Cold App Service / process startup delay before any AuthFlow stages run.

## Known But Undiagnosed Branches

### INV warm-host delay dominated by UserLoginUpdate

- **Observed (correlation `209679a12b75413a9d0d09d6a853bbc7`, INV Dev logstream `2026-12-11T03:55`):** AuthFlowComplete — TokenExchange 400ms; OnTokenValidated 11808ms; UserLoginUpdate **11584ms**; TenantResolution **169ms**; Claims 8ms; UserInfo 772ms; CookieIssuance 51ms; total 13782ms. Cookie issued successfully (`RedirectCompleted`).
- **Same request, post-cookie (does not block `/signin-oidc`):** background `AzureIdentityGetToken` for Graph photo **2591ms**; Graph photo Http404.
- **Code path (proven):** `OnTokenValidated` → `IBoIdentityDirectory.RecordSuccessfulLoginAsync` (`SqlIdentityDirectory`) only — open SQL connection, begin transaction, upsert `Identity.Users` / insert `Identity.UsersLogins`, commit. No Graph, role resolution, or profile-photo work inside `UserLoginUpdate`.
- **Tried / available:** AuthFlow stage timings above. Login SQL sub-stage fields (`LoginSqlOpenMs` / `LoginSqlBeginTxMs` / `LoginSqlUpsertMs` / `LoginSqlCommitMs`) were **absent** on this build’s `AuthFlowComplete` (pre–sub-stage SHARED-UI).
- **Missing evidence to promote a root cause:** one slow INV login after SHARED-UI with login SQL sub-stage diagnostics is deployed, showing which of `LoginSqlOpenMs` vs `LoginSqlUpsertMs` accounts for the ~11.6s.

## Known Limitations

- Sub-stage fields appear only after SHARED-UI containing login SQL diagnostics is referenced by the product host.
- Local Development SQL (`User Id=sa`) does not exercise hosted Managed Identity open latency.

## Related standards

- [authentication-standard.md](../../../architecture/identity-and-authentication/authentication-standard.md) — AuthFlow diagnostics and login SQL sub-stages
- [hosted-deployment.md](../../hosted-deployment.md) — `SQLAzureConnection` + Managed Identity
- [architecture/security.md](../../../architecture/security.md) — App Service MI → Azure SQL
