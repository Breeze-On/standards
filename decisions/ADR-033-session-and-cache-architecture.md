<!-- Classification: DEC; Scope: platform; Domain: Platform; Capability: SessionCache -->
# ADR-033: Session and Cache Architecture

Status: Accepted

## Context

BreezeOn applications already have multiple overlapping “session” and “cache” concepts: cookie authentication sessions ([ADR-012](ADR-012-cookie-session-management.md)), EAC Configuration Session workspace state ([ADR-020](ADR-020-configuration-session-cache.md)), Application Context bootstrap ([ADR-022](ADR-022-consumer-application-context-bootstrap.md)), authorization membership caches ([ADR-014](ADR-014-platform-authorization.md)), and UI working/dirty state. A Session & Cache Architecture workshop approved a unifying **state-ownership** model: approved ownership scopes, lifecycle vocabulary, startup phases, browser runtime rules, and cache governance as a **subset** of state governance.

Without a single architecture SSOT, agents and products risk inventing ownership scopes, treating Application Context as a security boundary, caching EAC-managed product data, or permanently blessing time-only caches.

## Decision

### State ownership first

Session & Cache Architecture governs **state ownership** first. Cache behavior is a subset of state governance. Working Data State, Application Context State, Navigation/Page State, and User Preferences State are state categories — not merely caches.

Living SSOT: [architecture/session-and-cache/](../architecture/session-and-cache/README.md).

### Runtime Session definition

A **Runtime Session** is the runtime state associated with an actor’s interaction with a BreezeOn application. Authentication and Session are separate concepts. Human users, AI agents, service accounts, and integrations may participate. The model must remain actor-agnostic and future-proof.

### Approved ownership scopes (closed)

Only these ownership scopes are approved:

- Platform Scope
- Application Scope
- Browser Scope
- Browser Tab Scope
- Page Scope

New ownership scopes require explicit architectural approval (deviation or ADR). Agents MUST challenge any state container or cache that does not clearly map to an approved scope.

### Common lifecycle

Approved lifecycle states across scopes: **Created**, **Active**, **Idle**, **Expired**, **Terminated**. Cookie idle/absolute lifetimes ([ADR-012](ADR-012-cookie-session-management.md)) remain authentication-ticket policy and are **not** the same vocabulary as runtime scope lifecycle.

### Application startup flow

Approved phases:

1. Platform Initialization (authentication occurs here)
2. Application Initialization
3. Navigation Resolution
4. Page Initialization (authorization is evaluated here for page access)
5. Page Stabilization
6. Page Reveal
7. Interactive State

Phases 5–7 map to Stability-First Loading ([ADR-032](ADR-032-stability-first-loading.md) / overlays). Do not re-specify loading philosophy here.

### State categories (summary)

| Category | Scope (typical) | Notes |
| --- | --- | --- |
| Authentication State | Platform | Owned by identity provider (current: Microsoft Entra ID); BreezeOn consumes identity |
| Authorization State | Page | Application-owned; page business rules; Access Denied vs normal UI |
| Application Context State | Browser Tab | AE GUID metadata; URL-derived when present; **not** a Session Scope, architecture layer, or security boundary |
| User Preferences State | Platform | Persistent across sessions; **not** Session State; storage is an implementation detail |
| Reference / static metadata | Application | Code-defined metadata and static resources may be cached; see Topic 9 below |
| Working Data State | Browser Tab | In-progress work prior to persistence; distinct from data caching |

### Topic 9 — product EAC-managed data (do not weaken)

Product applications (INV, QCR, future products) consume EAC-managed data **through queries, not caches**. Examples: DDL option retrieval, Values retrieval, member retrieval, search results, business/transactional data retrieval. Aligns with [ADR-008](ADR-008-query-driven-data-retrieval.md).

[ADR-020](ADR-020-configuration-session-cache.md) `EacConfigurationSession` is **EAC’s own** **Working Data State** (Browser Tab; baselines + dirty working copies) — not a general-purpose product cache and **not** a waiver of Topic 9 for product apps. Do not invent a separate ADR-033 category named Configuration Workspace State.

### Browser runtime behavior

- URL-derived state MUST survive refresh; non-URL page state MUST NOT survive refresh unless explicitly designed to.
- Browser tabs are independent runtime environments; state in one tab MUST NOT automatically modify another.
- F5 creates a new runtime instance while preserving URL-derived state (route, page parameters, AE, other URL state). Working Data / dirty / temporary UI / navigation memory are not preserved. Auth cookie survives F5 per ADR-012 (not rebuilt from URL).
- Logout terminates active BreezeOn runtime sessions and clears session state across approved scopes. Logout does **not** clear User Preferences.

### Cache governance (subset of state)

Every cache or state container MUST have a clearly defined approved-scope owner. Approved storage locations: **URL**, **Browser Memory**, **Browser Session Storage**, **Browser Local Storage**, **Database**. New scopes or storage locations require architectural approval.

Expiration is **lifecycle-driven** (owning scope terminates). Invalidation is **explicit and event-driven**. State MUST NOT be invalidated solely because of elapsed time; time-based invalidation requires explicit architectural justification and approval. Agents MUST challenge time-based invalidation proposals and unowned caches.

Applications MUST NOT automatically synchronize runtime state with other applications or replicate runtime state across server instances. The database is the authoritative durable store; servers are compute nodes.

### Architecture Validation Outcomes

Post-documentation Session & Cache validation completed. Living outcomes: [cache-governance.md](../architecture/session-and-cache/cache-governance.md) § Architecture Validation Outcomes.

| Item | Disposition | Approved successor (summary) |
| --- | --- | --- |
| ADR-020 Configuration Session | **RECLASSIFY** | Working Data State (Browser Tab) |
| ADR-012 Identity Gate cache | **REMOVE** | Keep gate policy; Page Scope lifecycle-scoped gate result (no TTL / process cache) |
| ADR-014 Authorization Code cache | **REMOVE** | Keep page authz + Page Initialization; Page Scope authorization runtime state (no TTL / process / cross-tab cache) |
| ADR-022 AE Bootstrap cache | **REFACTOR** | Keep bootstrap/AE metadata model; replace process absolute TTL with lifecycle-aligned Tab/circuit snapshot |
| Other in-scope process TTLs | None found | Cookie idle/absolute lifetimes remain auth-ticket policy |

None of the three SHARED-UI ~60s process TTL caches are retained as ADR-033-native. Current process TTL implementations remain **non-compliant current practice** until Shared-UI alignment remediates them.

### Diagnostics

Major startup milestones MUST be instrumented before performance targets are established. Applications, Shared-UI, and the platform MUST expose sufficient diagnostics to reconstruct runtime execution order. Full org observability remains deferred ([docs/observability.md](../docs/observability.md)); this ADR requires only lifecycle/startup diagnostics.

## Consequences

- [architecture/session-and-cache/](../architecture/session-and-cache/README.md) is the unifying AA for scopes, state categories, browser behavior, and cache governance.
- Peer trees (Identity, Authorization, App Context, App Configuration, UI dirty-state / loading) remain SSOTs for their mechanics; they gain thin pointers and disambiguation.
- Topic 9 stays binding for product EAC consumption; ADR-020 is **Working Data State**.
- Validation dispositions are binding architecture targets; Shared-UI / product alignment must remove or refactor the inventoried process TTL caches accordingly.
- Planning/Development agents challenge new ownership scopes, unapproved storage, time-only invalidation, and product-side EAC data caches.

## Related

- Living AA: [architecture/session-and-cache/README.md](../architecture/session-and-cache/README.md)
- [ADR-008](ADR-008-query-driven-data-retrieval.md) · [ADR-009](ADR-009-entra-oidc-cookie-authentication.md) · [ADR-012](ADR-012-cookie-session-management.md) · [ADR-014](ADR-014-platform-authorization.md) · [ADR-020](ADR-020-configuration-session-cache.md) · [ADR-022](ADR-022-consumer-application-context-bootstrap.md) · [ADR-032](ADR-032-stability-first-loading.md)
