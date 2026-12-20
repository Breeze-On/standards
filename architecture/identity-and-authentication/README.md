<!-- Classification: AA; Scope: platform; Domain: Security; Capability: Authentication -->
# Identity & Authentication

Owner: Architecture

**Start here** for Breeze On end-user authentication, Identity schema, App Registrations, tenant/hosting model, configuration, and local auth.

This is a **BreezeOn platform standard**. It applies to all current and future Breeze On applications unless a future ADR explicitly supersedes it. It is **not** an EAC-only design.

**Disambiguation:** Auth cookie / OIDC **session** mechanics live in this tree. Platform **Runtime Session** scopes, state ownership, startup placement, and cache governance live under [Session & Cache Architecture](../session-and-cache/README.md) ([ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md)).

| Document type | Location |
| --- | --- |
| **What** (this tree) | `architecture/identity-and-authentication/` |
| **Why** | [ADR-009](../../decisions/ADR-009-entra-oidc-cookie-authentication.md), [ADR-010](../../decisions/ADR-010-platform-identity-schema.md), [ADR-011](../../decisions/ADR-011-app-registration-per-customer-environment.md), [ADR-012](../../decisions/ADR-012-cookie-session-management.md), [ADR-013](../../decisions/ADR-013-microsoft-graph-directory-synchronization.md), [ADR-037](../../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md), [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md) (runtime state / scopes — peer) |
| **How** (related) | [database.md](../../docs/database.md), [environments.md](../../docs/environments.md), [hosted-deployment.md](../../docs/hosted-deployment.md) |

## Index

| Document | Covers |
| --- | --- |
| [Business vision](business-vision.md) | SaaS hosting, customer Entra tenants, OIDC, shared platform capability |
| [Cloud architecture](cloud-architecture.md) | One App Registration per customer-environment (shared by all products); product deployments + shared customer database |
| [Authentication standard](authentication-standard.md) | OIDC Authorization Code, SHARED-UI ownership, login/logout |
| [Session management standard](session-management-standard.md) | Cookie attributes, idle/absolute lifetimes, Data Protection hosting, logout vs Entra sign-out |
| [Identity schema standard](identity-schema-standard.md) | `Identity.Users` / `UsersLogins` / `Tenants` / `UserPhotos`, permanent key, customer-DB topology |
| [Directory synchronization standard](directory-synchronization-standard.md) | Manual Sync Now, full Graph sync, explicit `IsSyncEnabled`, soft-disable |
| [Configuration standard](configuration-standard.md) | `AUTHENTICATION__AUTHORITY` / `CLIENTID`; hosted `KEYVAULT__URI`; local `CLIENTSECRET`; secret lifecycle |
| [Secret catalog](../shared-runtime/secret-catalog.md) | Logical IDs, classification, Topic 35 names |
| [Local development standard](local-development-standard.md) | `BreezeOn-LOCAL`, same OIDC for interactive local; smoke-harness TestAuth sole bypass exception ([ADR-034](../../decisions/ADR-034-smoke-test-auth-harness.md)) |
| [ADR-034 Smoke TestAuth](../../decisions/ADR-034-smoke-test-auth-harness.md) | Established UI Smoke Layer 1 TestAuth + Smoke Test User exception (SHARED-UI; never hosted DEV/UAT/PRD) |
| [Customer authentication onboarding](../../runbooks/customer-onboarding-authentication.md) | **Mandatory** slice runbook — Workflows A–F (App Registration, consent, first login, optional Graph sync) |
| [Customer Onboarding Master Flow](../../runbooks/customer-onboarding-master-flow.md) | **End-to-end** operator SSOT — intake + go-live checklist; sequence: A–E → G → F → go-live (runbooks/) |
| [Future roadmap](future-roadmap.md) | **Planned / not shipped** — delta, schedule, Blob photos, Tenants UI, onboarding automation, roles, SCIM, SSO |

SQL Managed Identity for Azure SQL is **orthogonal** and remains in [security.md](../security.md).

## Implementation ownership

| Concern | Owner |
| --- | --- |
| Authentication framework (OIDC + cookies + Identity directory + Graph sync/photo) | **Current:** [breezeon-system-shared-ui](https://github.com/Breeze-On/breezeon-system-shared-ui) (`BreezeOn.UI`). **Approved target:** `BreezeOn.Runtime` ([ADR-036](../../decisions/ADR-036-shared-runtime-repository-ownership.md)); not migrated in Topic 1. Login/logout navigation stays SHARED-UI. |
| Identity schema T-SQL definitions / seed placeholders | breezeon-system-admin-eac (`sql/current_model/` — [ADR-031](../../decisions/ADR-031-schema-ownership-and-current-model-ssot.md)) |
| Physical `Identity.*` tables | Customer database (shared by all products in that customer-environment) |
| First product host | EAC (`breezeon-system-admin-eac`) — consumes shared framework; does not own the platform standard |

## Definition of Done (mandatory)

Any change affecting authentication architecture, Identity schema, App Registration strategy, tenant strategy, authentication environment variables, local development authentication, session/cookie policy, Key Vault credential storage, or customer onboarding authentication **must** update this tree and related ADR(s) in the **same change set**. When the **end-to-end** onboarding sequence or checkpoints change, also update the [Customer Onboarding Master Flow](../../runbooks/customer-onboarding-master-flow.md). See [documentation.md](../../docs/documentation.md) § Definition of Done.
