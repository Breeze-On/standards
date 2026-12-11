<!-- Classification: OPS; Scope: platform; Domain: Operations; Capability: Troubleshooting -->
# Identity SQL connection open blocks `/signin-oidc`

Owner: Operations

| Field | Value |
| --- | --- |
| **Title** | Identity SQL connection open blocks `/signin-oidc` |
| **Status** | Active |
| **Related symptoms** | [Post-MFA `/signin-oidc` delayed before app loads](../symptoms/post-mfa-signin-oidc-delayed.md) |
| **First Confirmed** | 2026-12-11 |
| **Last Validated** | 2026-12-11 |

## Summary

Interactive login waits on the first `SqlConnection.OpenAsync` inside `UserLoginUpdate` (`RecordSuccessfulLoginAsync`). Hosted App Service connection strings use `Authentication=Active Directory Managed Identity`, so that open includes Entra MI token acquisition; that open can take ~10+ seconds while the subsequent Identity SQL work on the same callback is fast.

## Failure mechanism

1. OIDC `/signin-oidc` runs `OnTokenValidated`.
2. `UserLoginUpdate` calls `SqlIdentityDirectory.RecordSuccessfulLoginAsync`.
3. First step is `IBoIdentityConnectionFactory.CreateOpenConnectionAsync` → `SqlConnection.OpenAsync` (stage `IdentitySqlConnectionOpen` / `LoginSqlOpenMs`).
4. Cookie issuance cannot proceed until that stage completes.
5. Later on the same request, `TenantResolution` opens a second Identity connection (`IdentitySqlConnectionOpen` again) in milliseconds, proving the Identity upsert/tenant SQL path itself is not the multi-second cost once a connection/token path is warm.

## Diagnostic evidence

Confirm all of:

- Symptom matches [post-MFA `/signin-oidc` delayed](../symptoms/post-mfa-signin-oidc-delayed.md).
- `AuthFlowComplete` … `RedirectCompleted` shows `LoginMs` dominating total duration.
- `LoginSqlOpenMs` ≈ `LoginMs` (and ≫ `LoginSqlUpsertMs` / `LoginSqlBeginTxMs` / `LoginSqlCommitMs`).
- Same correlation: second `IdentitySqlConnectionOpen` during `TenantResolution` is small (typically &lt; 100ms).

## Recovery

1. Confirm evidence above on the slow login (`CorrelationId`).
2. Ensure the host uses SHARED-UI `AddBreezeOnSqlIdentityConnection` (platform background SQL / MI warmup). Redeploy so process start emits `SqlMiWarmupStarted` / `SqlMiWarmupSucceeded` (category `BreezeOn.UI.Authentication.SqlMiWarmup`) **before** interactive login. Do **not** add product-specific warmup; do **not** move Graph photo work back onto the OIDC critical path.
3. Re-measure: `LoginSqlOpenMs` should drop to the same order as the second-open / `TenantResolution` open.

## Prevention

- [authentication-standard.md](../../../architecture/identity-and-authentication/authentication-standard.md) — SQL / MI warmup platform standard + AuthFlow login SQL sub-stages
- [hosted-deployment.md](../../hosted-deployment.md) — `SQLAzureConnection` + Managed Identity + warmup step
- [architecture/security.md](../../../architecture/security.md) — App Service MI → Azure SQL

## Related symptoms

- [Post-MFA `/signin-oidc` delayed before app loads](../symptoms/post-mfa-signin-oidc-delayed.md)

## Illustrative occurrences

### 2026-12-11 · INV · Dev

- Correlation `c11f01e83bc24db5a171e2625cf6c685`
- `AuthFlowComplete` … `RedirectCompleted`: LoginMs 11947; LoginSqlOpenMs **10898**; BeginTx 37; Upsert 331; Commit 39; TenantResolution 80
- Second `IdentitySqlConnectionOpen` (TenantResolution): **8ms**
