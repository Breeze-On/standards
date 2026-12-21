<!-- Classification: AA; Scope: platform; Domain: Security; Capability: Authentication -->
# Cloud architecture — App Registration strategy

Owner: Architecture

## Customer environments

This section is the **Entra / App Registration / shared customer database** binding for end-user authentication. Full Azure estate cardinality (subscription, resource group, App Service Plan, Key Vault, SQL Server, SQL Database, App Registration; Applications 1..N): [ADR-035](../../decisions/ADR-035-customer-environment-architecture.md) · [`breezeon-system-infrastructure` customer-environment](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/customer-environment.md).

Approved hosting and identity binding:

- **One App Registration per customer-environment**, named `{Customer}-{ENV}` (e.g. `CustomerA-DEV`). Product tokens do **not** appear in the registration name.
- **One product application deployment per product** in that customer-environment (e.g. EAC-DEV and VMR-DEV are separate App Services). Product deployment ≠ product App Registration.
- **One customer database per customer-environment**, shared by all product applications in that environment (Identity schema + business schemas). See [identity-schema-standard.md](identity-schema-standard.md) and [ADR-010](../../decisions/ADR-010-platform-identity-schema.md).
- All product deployments in the same customer-environment **share** `AUTHENTICATION__AUTHORITY`, `AUTHENTICATION__CLIENTID`, and the same App Registration client secret. Each deployment keeps its **own** host-only application cookie. Shared Identity directory and shared App Registration ≠ shared SSO cookie. See [ADR-012](../../decisions/ADR-012-cookie-session-management.md).

Illustrative naming:

| Example App Registration | Meaning |
| --- | --- |
| `CustomerA-DEV` | Customer A, DEV (all products in that environment) |
| `CustomerA-UAT` | Customer A, UAT |
| `CustomerA-PRD` | Customer A, PRD |
| `CustomerB-DEV` | Customer B, DEV |
| `CustomerB-UAT` | Customer B, UAT |
| `CustomerB-PRD` | Customer B, PRD |

BreezeOn owns the App Registration and its home-tenant service principal. Customer admin consent creates an Enterprise Application in the customer tenant (one consent relationship per customer-environment). The home-tenant service principal is required for BreezeOn-tenant client-credentials token issuance and is not a second App Registration.

Which home tenants may sign in (for example BreezeOn + Customer A) is configured **on the App Registration in Microsoft Entra**, not in application code. There is no `AUTHENTICATION__TENANTID` and no `Identity.AllowedTenants` table.

**`Identity.Tenants` is not a login allowlist.** It is a platform registry of Entra tids observed in the customer database (login discovery) plus explicit directory-sync enablement (`IsSyncEnabled`). Sign-in eligibility remains Entra App Registration configuration only. See [directory-synchronization-standard.md](directory-synchronization-standard.md) and [ADR-013](../../decisions/ADR-013-microsoft-graph-directory-synchronization.md). Application permission `User.Read.All` (admin consent) on the same App Registration enables Graph directory sync and login-time profile photo refresh.

## Internal BreezeOn registrations

| App Registration | Purpose |
| --- | --- |
| `BreezeOn-LOCAL` | Shared local development for **all** BreezeOn applications (same shared-registration pattern) |
| `BreezeOn-DEV` | BreezeOn-operated shared DEV when used |
| `BreezeOn-UAT` | BreezeOn-operated shared UAT when used |
| `BreezeOn-PRD` | BreezeOn-operated shared PRD when used |

Distinguish **customer-environment registrations** from **internal BreezeOn registrations**. Do not reuse a customer-environment ClientId for local development; use `BreezeOn-LOCAL`.

## Implications

| Concern | Practice |
| --- | --- |
| Secret blast radius | **Accepted concentration tradeoff:** one client secret (and shared Graph `User.Read.All`) compromise affects all products in that customer-environment — intentional for suite-wide shared identity, not an oversight. Rationale: one registration per customer-environment keeps redirect/consent/ops coherent across products ([ADR-011](../../decisions/ADR-011-app-registration-per-customer-environment.md)). Rotate once on the App Registration and once in the CE Key Vault; update local User Secrets when applicable. Until Topic 3, current SHARED-UI hosts still bind `AUTHENTICATION__CLIENTSECRET`. |
| Redirect URI sprawl | Every product base URL registers `{base}/signin-oidc` and `{base}/signout-callback-oidc` on the shared App Registration. Entra supports many redirect URIs on one registration. |
| Logout coupling | Entra end-session for that client ends IdP SSO for all products on the registration. Other products’ application cookies remain until idle/absolute expiry or the next challenge. |
| Cookie SSO | Shared ClientId enables Entra-level silent re-auth across products. It does **not** share `BreezeOn.Auth` across hosts. Cross-app application-cookie SSO remains [future roadmap](future-roadmap.md). |
| Migration | Consolidate any product-scoped registrations (e.g. historical `*-EAC-*` names) into `{Customer}-{ENV}`. Point all product hosts at the shared ClientId/Secret; register all redirect URIs; retire old registrations after cutover. |

Per-product App Registrations within a customer-environment are **not** the platform standard. Exceptions require a superseding ADR (see [ADR-011](../../decisions/ADR-011-app-registration-per-customer-environment.md)).

## Related

- Customer Environment App Registration **provisioning** (Topic 12 display name, multitenant, one shared password credential stored as `ce-authentication-clientsecret`): [`breezeon-system-infrastructure` architecture/infrastructure-identity.md](https://github.com/Breeze-On/breezeon-system-infrastructure/blob/main/architecture/infrastructure-identity.md). Infrastructure V1 ENSURE creates the initial hosted secret with a 2-year lifetime and reuses a verified pair (current). Infrastructure V2 GENERATE is the Approved target owner of that create/reuse path when implemented ([ADR-038](../../decisions/ADR-038-infrastructure-v2-provisioning-operations.md)). Operators monitor expiry. Ordinary V1 ENSURE never rotates. This Identity document remains SSOT for multitenant authentication. Hosted DEV confidential-client authentication remains secret-based; the approved hosted store is the CE Key Vault ([ADR-037](../../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md)). Until Topic 3, applications have not switched. Do not invent a credential-free hosted mechanism.
- [Customer authentication onboarding](../../runbooks/customer-onboarding-authentication.md) (operator runbook)
- [Configuration standard](configuration-standard.md)
- [Local development standard](local-development-standard.md)
- [Session management standard](session-management-standard.md)
- [ADR-011](../../decisions/ADR-011-app-registration-per-customer-environment.md)
