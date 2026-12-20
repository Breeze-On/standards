<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: SharedRuntime -->
# Shared runtime ownership matrix

Owner: Architecture

Agent-facing projection of **approved ADRs** and current implementation evidence. Decision: [ADR-036](../../decisions/ADR-036-shared-runtime-repository-ownership.md). Index: [README.md](README.md).

This matrix does **not** outrank ADRs. If this matrix and an ADR conflict: identify the contradiction, resolve it through STANDARDS ADR/documentation governance, and update the affected authoritative documents together. Never silently select the matrix or the ADR.

Columns: Architecture owner / Current implementation owner / Target implementation owner / Consumers / Enforcement owner / Status.

Approved architecture is the architecture owner plus the approved target implementation owner. Current implementation is the shipped owner. Target implementation is the approved owner after the assigned future topic. Planned future capabilities are labeled as not implemented.

| Capability | Architecture owner | Current implementation | Target implementation | Consumers | Enforcement owner | Status |
| --- | --- | --- | --- | --- | --- | --- |
| Cross-app runtime architecture and contracts | STANDARDS | STANDARDS docs | STANDARDS | All repos | STANDARDS | Architecture owner unchanged |
| End-user OIDC + cookie authentication framework | STANDARDS Identity AA · [ADR-009](../../decisions/ADR-009-entra-oidc-cookie-authentication.md) · [ADR-036](../../decisions/ADR-036-shared-runtime-repository-ownership.md) | SHARED-UI `BreezeOn.UI` | `BreezeOn.Runtime` | Authenticated hosts | STANDARDS + runtime tests after move | Approved architecture: runtime. Current implementation: SHARED-UI. Target not migrated in Topic 1. |
| Login/logout navigation and route-gate presentation | STANDARDS UI + Identity | SHARED-UI Razor | SHARED-UI | UI hosts | SHARED-UI | Approved architecture and current implementation: SHARED-UI; stays |
| Backend authorization services and page catalog types | STANDARDS Authorization AA · [ADR-014](../../decisions/ADR-014-platform-authorization.md) | SHARED-UI | `BreezeOn.Runtime` | Hosts + UI route view | STANDARDS + runtime | Approved architecture: runtime. Current implementation: SHARED-UI. Target not migrated in Topic 1. EAC keeps Security DDL. |
| Page catalogs, AttributeCode policy, Home/nav visibility composition | STANDARDS page-security | Each application | Application | That app | App tests | Approved architecture and current implementation; stays |
| Identity/Security/System DDL | [ADR-031](../../decisions/ADR-031-schema-ownership-and-current-model-ssot.md) | EAC | EAC | Data-owning hosts | EAC schema governance | Approved architecture and current implementation; stays |
| Microsoft Graph directory client, sync, photo SQL store | [ADR-013](../../decisions/ADR-013-microsoft-graph-directory-synchronization.md) | SHARED-UI | `BreezeOn.Runtime` | EAC Sync Now + login photo refresh | Runtime tests | Approved architecture: runtime. Current implementation: SHARED-UI. Target not migrated in Topic 1. Graph credential mode is Topic 2. |
| People Picker / avatar presentation | STANDARDS UI | SHARED-UI | SHARED-UI | Product pages | SHARED-UI | Approved architecture and current implementation; stays. SQL queries move with runtime. |
| SQL Identity services, connection factory, warmup, MI token diagnostics, Managed Identity helpers | STANDARDS authentication-standard | SHARED-UI | `BreezeOn.Runtime` | Data-owning hosts | Topic 4 then Topic 6 | Approved architecture: runtime. Current implementation: SHARED-UI plus duplicated host `SetProvider`. |
| Hosted SQL MI provider registration (`Extensions.Azure` + `SetProvider`) | STANDARDS hosted-deployment | Each data-owning host | `BreezeOn.Runtime` (Topic 4) | EAC, ENGINE, INV, QCR | Topic 6 | Current implementation duplicated. Target approved; Topic 4 implements. |
| Product/ENGINE business SQL factories and EF | Application or ENGINE | Same | Same | That host | Host tests | Approved architecture and current implementation; stays. ENGINE Process API factory stays ENGINE; it consumes shared MI registration from runtime after Topic 4. |
| Runtime Azure identity, MI, KV RBAC, CE resources | Infra identity architecture | Infrastructure provisioning | Infrastructure | All App Services | Infra ENSURE | Implemented grants. Apps do not yet consume KV. |
| Key Vault consumption and secret caching | STANDARDS [secret catalog](secret-catalog.md) · [ADR-037](../../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md); infra owns vault/RBAC/URI | `BreezeOn.Runtime` | `BreezeOn.Runtime` | Hosts that need classified secrets after Topic 3 | Runtime tests; Topic 6 checkers later | Implemented in runtime. Applications have not yet switched. Gallery does not consume Key Vault. |
| Managed Identity credential helpers for Azure resources other than SqlClient internals | Infra for identity rules; STANDARDS for app contract | `BreezeOn.Runtime` system-assigned helper | `BreezeOn.Runtime` | Runtime consumers | Runtime tests | Implemented for Key Vault. System-Assigned MI only. SQL `SetProvider` remains Topic 4. |
| Shared backend configuration and diagnostics | STANDARDS + infra injection | Hosts bind keys; SHARED-UI owns option/diagnostic types | Hosts bind; `BreezeOn.Runtime` owns shared option and diagnostic types | Hosts | Topic 6 | Current implementation mixed. Target approved. |
| CE / `infrastructure.json` contracts | Infrastructure | Infrastructure + app repos | Same | Apps | Infra CI | Approved architecture and current implementation; stays |
| Service discovery | STANDARDS when designed | None; BaseUrl is static config | `BreezeOn.Runtime` for any shared resolver; hosts supply/consume values; PE keeps `ProcessEngine:BaseUrl` | PE consumers | Topic 5 | Planned future capability. Future Validation. |
| Process orchestration, Process Runtime HTTP, Client SDK, GenerateSequence library, `Global` schema, ENGINE-specific business and SQL | STANDARDS PE matrix | Process Engine repo | ENGINE | INV, QCR, future PE consumers | PE tests | Approved architecture and current implementation: ENGINE; stays. Do not move Process Runtime into `breezeon-system-runtime`. |
| ENGINE `/api/v1` authentication | STANDARDS + infra identity | ENGINE host anonymous | ENGINE host, using runtime MI/JWT helpers when Topic 5 implements them | Client callers | Topic 5 | Not implemented |
| Generic HTTP connection management and resilience | STANDARDS once approved | None | `BreezeOn.Runtime` | PE Client and future HTTP callers | Topic 5–6 | Planned future capability. Not implemented. PE Client MAY reference `BreezeOn.Runtime` in Topic 5; must never depend on `BreezeOn.UI`. |
| Future asynchronous communication | STANDARDS when approved | None | Unassigned until a capability exists | None | Architectural review | Not implemented |
| UI-specific session and browser behavior, theme/locale cookies, ADR-033 browser scopes | STANDARDS Session & Cache + UI | SHARED-UI + hosts | SHARED-UI + hosts | UI hosts | Session & Cache review | Approved architecture and current implementation; stays. Secret caches stay out of ADR-033 storage list and belong to runtime + security SSOTs. |
| Page Scope store implementation | [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md) | SHARED-UI Session | `BreezeOn.Runtime` | UI hosts | Session & Cache | Approved architecture: runtime store. Current implementation: SHARED-UI. Migration must preserve ADR-033 lifecycle, scope, invalidation, and behavioral contracts. |
| Page Scope navigation integration | ADR-033 | SHARED-UI router | SHARED-UI | UI hosts | Session & Cache | Approved to remain in SHARED-UI. UI continues to call `BeginPage`; runtime owns the store after migration. |
| Data Protection application name, Development cookie name isolation | [ADR-012](../../decisions/ADR-012-cookie-session-management.md) | Each host | Each host | That host | Host review | Approved architecture and current implementation; stays |
| Smoke TestAuth harness | [ADR-034](../../decisions/ADR-034-smoke-test-auth-harness.md) | SHARED-UI | `BreezeOn.Runtime` handler; product tests keep calling it; Gallery remains unauthenticated | Product smoke hosts | Testing SSOT | Approved architecture: runtime. Current implementation: SHARED-UI. |
| AE bootstrap SQL, DE lookup SQL, process-initiation config SQL | STANDARDS AE/DE | SHARED-UI | `BreezeOn.Runtime` | INV, QCR, EAC pages | Runtime + UI tests | Approved architecture: runtime. Current implementation: SHARED-UI. AE gate/selection UI stays SHARED-UI. EAC keeps System SPs. |
| Shared runtime validation and compliance | STANDARDS | Partial infra naming + `infrastructure.json` CI | STANDARDS rules; runtime/PE/UI/infra checkers | All consumer repos | Topic 6 | Partial |

Hosted Graph uses the same vault-backed CE client secret as OIDC after Topic 3 host alignment. Current SHARED-UI Graph clients still bind `AUTHENTICATION__CLIENTSECRET`.

## Topic 3 checklist

Mandatory five-application alignment is defined in [README.md](README.md) § Topic 3 five-application checklist. Topic 3 cannot treat application alignment as optional.
