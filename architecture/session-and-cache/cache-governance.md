<!-- Classification: AA; Scope: platform; Domain: Platform; Capability: SessionCache -->
# Cache governance

Owner: Architecture

Related: [README.md](README.md) · [ADR-033](../../decisions/ADR-033-session-and-cache-architecture.md) · [state-categories.md](state-categories.md)

Cache behavior is a **subset** of state governance. Approved caches are owned state containers that happen to use caching — not a parallel architecture. Prefer lifecycle and event-driven management over time-only invalidation.

## Ownership

Every cache or state container MUST have a clearly defined owner among the approved scopes:

- Platform Scope
- Application Scope
- Browser Scope
- Browser Tab Scope
- Page Scope

Caches and state containers MUST NOT introduce new ownership scopes. Any proposal that requires a new ownership scope is a standards deviation and requires explicit architectural justification and approval.

**Agent responsibility:** Agents MUST challenge any cache or state container that does not clearly map to an approved scope.

## Approved storage locations

State and cache storage locations MUST be explicitly approved:

| Location |
| --- |
| URL |
| Browser Memory |
| Browser Session Storage |
| Browser Local Storage |
| Database |

State and caches MUST NOT introduce unapproved storage locations. New locations require explicit architectural justification and approval.

Secrets and credential storage remain under security / hosting SSOTs — not expanded by this list. The runtime process-local secret cache is owned by `BreezeOn.Runtime`, lives in host process memory, and is outside ADR-033 browser scopes. Its 15-minute refresh and 24-hour maximum age are approved security freshness controls ([ADR-037](../../decisions/ADR-037-key-vault-consumption-and-authentication-credential-modernization.md)).

## Expiration strategy

State expiration is **lifecycle-driven** rather than time-driven. Expiration occurs when the owning scope terminates.

| Scope / category | Typical termination |
| --- | --- |
| Page Scope | Page navigation |
| Browser Tab Scope | Refresh or tab close |
| Browser Scope | Browser close |
| Platform Scope | Logout or identity provider session termination |
| User Preferences | Do not automatically expire |

## Invalidation strategy

Invalidation MUST be **explicit and event-driven**.

Allowed triggers:

- User actions
- Business events
- Configuration changes
- Application events
- Explicit refresh operations

State MUST NOT be invalidated solely because of elapsed time. Time-based invalidation requires explicit architectural justification and approval.

**Agent responsibility:** Agents MUST challenge time-based invalidation proposals.

## Cross-application synchronization

Applications are independent runtime environments.

- Applications MUST NOT automatically synchronize runtime state with other applications.
- Applications observe changes through explicit queries and refresh operations.
- Applications MUST NOT push runtime state changes to other applications.

## Cross-server / multi-instance behavior

Runtime state is local to the owning scope and MUST NOT be replicated across servers.

- Servers are compute nodes.
- The database is the authoritative durable state store.
- Runtime state MUST NOT be synchronized between server instances.

## Topic 9 cross-link (product EAC data)

Product applications MUST NOT cache EAC-managed business/query data — [state-categories.md](state-categories.md) § Topic 9. ADR-020 is EAC workspace/working-copy state, not a Topic 9 waiver.

## EAC Configuration Session mapping

[configuration-session-cache.md](../app-configuration/configuration-session-cache.md) / [ADR-020](../../decisions/ADR-020-configuration-session-cache.md) is **Working Data State** under Browser Tab Scope (EAC’s own configuration workspace / baselines + dirty working copies). It is **not** a Topic 9 waiver for product apps and is **not** classified primarily as a cache. Do **not** invent a separate ADR-033 category named Configuration Workspace State. Mechanics remain in the App Configuration SSOT.

## Architecture Validation Outcomes

Session & Cache Architecture validation is **complete** for the ADR-033 pending backlog. Findings report: [session-and-cache-architecture-validation-review.md](../../docs/plans/in-progress/session-and-cache-architecture-validation-review.md). Shared-UI / product remediation (WS-S1–WS-P3) is **implemented** — [implementation report](../../docs/plans/implemented/session-and-cache-consolidated-remediation-implementation-report.md).

| Item | Disposition | Approved target (architecture) | Current practice (implemented) |
| --- | --- | --- | --- |
| ADR-020 Configuration Session | **RECLASSIFY** | **Working Data State**, Browser Tab Scope | Mechanism matches; EAC vocabulary aligned |
| ADR-012 Identity Gate cache | **REMOVE** | Keep Identity Gate **policy**; hold gate result as **Page Scope** lifecycle state (seed from Database at page entry; terminate on navigation). No TTL, no process-wide / Application Scope cache | `IBoPageScopeRuntimeState` + `SqlIdentitySessionGate` (no process TTL) |
| ADR-014 Authorization Code cache | **REMOVE** | Keep page authorization + Page Initialization; hold authorization runtime state as **Page Scope** (seed from Database at Page Initialization; terminate on navigation; no cross-tab retention; privileged writes re-query Database). No TTL, no process-wide / Application Scope cache | `IBoPageScopeRuntimeState` + `SqlBoAuthorizationService` (no process TTL) |
| ADR-022 AE Bootstrap cache | **REFACTOR** | Keep bootstrap/resolution and Application Context as Browser Tab metadata / URL-derived state; replace absolute process TTL `IMemoryCache` with lifecycle-aligned Browser Tab / circuit-scoped snapshot + event-driven refresh | Circuit-scoped `SqlBoApplicationAccessBootstrap` snapshot; `Invalidate` on membership changes |
| Other related TTLs | Closed for this set | Cookie idle/absolute lifetimes remain ADR-012 auth-ticket policy (not a TTL-cache backlog item). No additional in-scope process TTL caches found | — |

**None** of the three former SHARED-UI ~60s process TTL caches remain in current practice.

New time-only caches proposed after ADR-033 still require explicit architectural justification and approval (deviation or ADR).
