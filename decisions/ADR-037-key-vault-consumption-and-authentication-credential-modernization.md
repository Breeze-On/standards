<!-- Classification: DEC; Scope: platform; Domain: Engineering; Capability: AdrProcess -->
# ADR-037: Key Vault consumption and authentication credential modernization

Status: Accepted

## Context

Customer Environments already provision one Key Vault and vault-scope Key Vault Secrets User on every approved App Service System-Assigned Managed Identity ([ADR-035](ADR-035-customer-environment-architecture.md)). Applications did not consume that vault. Hosted confidential-client authentication previously stored `AUTHENTICATION__CLIENTSECRET` in App Service settings ([ADR-009](ADR-009-entra-oidc-cookie-authentication.md), [ADR-011](ADR-011-app-registration-per-customer-environment.md)). Infrastructure provisioning never wrote that setting. Initial App Registration password-credential create ownership later moved to infrastructure V1 ENSURE (current implementation). Infrastructure V2 GENERATE is the Approved target owner of that create/reuse/verify path when implemented ([ADR-038](ADR-038-infrastructure-v2-provisioning-operations.md)).

Federated identity credentials per App Service were evaluated and rejected: Entra allows at most 20 federated credentials per App Registration, which does not scale with Customer Environment application cardinality 1..N on the approved single shared registration. User-Assigned Managed Identities, extra App Registrations, per-application Graph consent, App Service Key Vault references, secret-level RBAC, Redis, and new Azure services were also rejected.

## Decision

- STANDARDS owns secret classification, logical IDs, and consumption contracts. The initial catalog is [`architecture/shared-runtime/secret-catalog.md`](../architecture/shared-runtime/secret-catalog.md).
- `breezeon-system-runtime` / `BreezeOn.Runtime` is the only shared Key Vault retrieval, cache, refresh, and hosted confidential-client credential-acquisition implementation.
- Hosted Key Vault access uses system-assigned `ManagedIdentityCredential` only. `DefaultAzureCredential` and User-Assigned Managed Identity are prohibited on App Service.
- Hosted DEV confidential-client authentication uses **one shared client secret per Customer Environment App Registration**, stored once in the CE Key Vault as Topic 35 name `ce-authentication-clientsecret`.
- Infrastructure owns initial create, store, and verify of that secret after Customer Environment apply. **Current implementation (V1):** ENSURE performs that step. **Approved target (V2, not implemented):** GENERATE performs the equivalent create/reuse/verify path ([ADR-038](ADR-038-infrastructure-v2-provisioning-operations.md)). Initial Entra credential lifetime is 2 years. Operators monitor expiry. Ordinary V1 ENSURE never rotates a valid secret. Controlled rotation is future work and is not performed by ordinary provisioning create/reuse.
- Runtime discovers the vault from non-secret `KEYVAULT__URI`. Runtime does not invent vault names.
- Runtime prefetches catalog secrets, serves confidential-client operations from process memory, refreshes every 15 minutes by checking secret version and reading the value only when the version changed or the cache is empty, single-flights concurrent retrieval, and fails closed when a secret exceeds **24 hours** from the last successful Key Vault retrieval or revalidation. This 24-hour maximum age is an approved security freshness control, not an ADR-033 browser-scope TTL.
- If refresh fails and cached age is still within 24 hours, runtime continues using the cached value and emits a degraded diagnostic. After 24 hours, OIDC token exchange and Graph fail closed.
- Preserve vault-scope Key Vault Secrets User on all approved CE App Services, including Gallery. The Customer Environment is the Key Vault secret-access security boundary. Same-CE applications can read shared vault secrets. Secret-level RBAC, custom roles, and per-application secret permission management are not used.
- Infrastructure injects `KEYVAULT__URI` on hosts that consume classified secrets. Gallery retains vault-scope RBAC and does not consume Key Vault. Provisioning never writes `AUTHENTICATION__CLIENTSECRET` and never writes secret values into Git, App Settings, Bicep, GitHub, logs, or Runtime. Bicep does not declare Key Vault secret resources. V1 ENSURE creates the initial CE authentication secret after apply when both the Entra credential and vault secret are missing; V2 GENERATE will own the equivalent step when implemented.
- Local development continues to use `BreezeOn-LOCAL` User Secrets. Smoke TestAuth continues without Key Vault or Managed Identity.
- Interactive protocol remains ASP.NET Core OpenIdConnect + Cookies. Microsoft.Identity.Web is not introduced.
- Graph permission and consent architecture stay unchanged. Hosted Graph uses the same vault-backed CE client secret as OIDC after Topic 3 host alignment.
- Certificate-based confidential-client authentication must be evaluated before PRD. Topic 2 does not design or implement certificates.
- Topic 2 implements runtime capabilities and STANDARDS/infra contracts. Topic 3 aligns EAC, ENGINE, SHARED-UI/Gallery, INV, and QCR and removes superseded SHARED-UI credential implementations. Until Topic 3 ships, current application hosts still use SHARED-UI configuration binding.

## Consequences

- ADR-009, ADR-011, ADR-013, and ADR-036 are amended in this change set.
- Applications must not implement local Key Vault clients, store the hosted client secret in App Service settings, or invent vault names.
- Live Customer Environment hosts receive `KEYVAULT__URI` only after a later authorized provisioning apply. Topic 2 does not claim that live apply or Topic 3 host switch has occurred.
- ENGINE `/api/v1` authentication, SQL MI centralization, and Topic 6 checkers remain later topics.
