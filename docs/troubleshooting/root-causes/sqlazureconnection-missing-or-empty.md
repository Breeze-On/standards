<!-- Classification: OPS; Scope: platform; Domain: Operations; Capability: Troubleshooting -->
# SQLAzureConnection missing or empty

Owner: Operations

| Field | Value |
| --- | --- |
| **Title** | SQLAzureConnection missing or empty |
| **Status** | Active |
| **Related symptoms** | [Provider login succeeds but app session is missing](../symptoms/provider-login-succeeds-app-session-missing.md) |
| **First Confirmed** | 2026-12-03 — date of first evidence-qualified confirmation |
| **Last Validated** | 2026-12-03 — date last re-confirmed against current platform architecture |

Update **Last Validated** when the root cause is re-confirmed. Do **not** bump it solely because prose or formatting was edited. Set **First Confirmed** once at evidence-qualified creation (immutable except correction of an erroneous date).

## Summary

Missing or empty platform `SQLAzureConnection` aborts identity persistence on `OnTokenValidated`; the app session cookie is never established; the host re-challenges — appearing as an MFA / account-picker loop.

## Failure mechanism

Post-provider callback → Identity SQL open via `SqlIdentityConnectionFactory` → empty connection string → exception → session establishment aborted.

## Diagnostic evidence

- `ArgumentException: connectionString is empty` on the Identity / `OnTokenValidated` path (`SqlIdentityConnectionFactory`)
- App Service Connection strings: name `SQLAzureConnection` absent or empty

## Recovery

Follow the platform SSOT — do not redefine the connection-string contract here:

1. Set `SQLAzureConnection` on the App Service per [`../../hosted-deployment.md`](../../hosted-deployment.md) § Hosted database connection (name, type **SQLAzure**, Managed Identity connection string shape, MI SQL grant).
2. Restart the host if configuration is not hot-reloaded.
3. Retry login and confirm the app session cookie is established.

## Prevention

- Hosted checklist: [`../../hosted-deployment.md`](../../hosted-deployment.md) § Hosted database connection — ensure every data-owning App Service (including new product hosts) receives `SQLAzureConnection` before first hosted login validation.
- Access model: [`../../../architecture/security.md`](../../../architecture/security.md) (`SQLAzureConnection` rows).

## Related symptoms

- [Provider login succeeds but app session is missing](../symptoms/provider-login-succeeds-app-session-missing.md)

## Illustrative occurrences

### 2026-12-03 · INV · Dev

- Hosted INV Dev showed apparent MFA / account-picker loop; local login OK.
- Logs: `ArgumentException: connectionString is empty` during `OnTokenValidated` / `SqlIdentityConnectionFactory`.
- App Service `breezeon-corp-fin-inv-dev` missing `SQLAzureConnection` (EAC Dev had it).
- Aligns with recovery via setting the AA connection string (+ MI grant as required by the hosting standard).
