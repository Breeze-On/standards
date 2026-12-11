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

Secrets and credential storage remain under security / hosting SSOTs — not expanded by this list.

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

[configuration-session-cache.md](../app-configuration/configuration-session-cache.md) / [ADR-020](../../decisions/ADR-020-configuration-session-cache.md) maps under Browser Tab–scoped EAC configuration workspace / working-copy state. Classification (**Working Data State** vs **Configuration Workspace State**) is **Pending Architecture Validation** — see below. Mechanics remain in the App Configuration SSOT.

## Pending Architecture Validation

The following existing time-based (~60s TTL) caches are **current practice inventory only**. They are **not** permanently approved long-term exceptions under ADR-033.

| Candidate | Pointer | Notes |
| --- | --- | --- |
| Identity Gate cache | [ADR-012](../../decisions/ADR-012-cookie-session-management.md) · session-management-standard | Process-local ~60s |
| Authorization Code cache | [ADR-014](../../decisions/ADR-014-platform-authorization.md) · authorization-standard | Process-local ~60s |
| AE Bootstrap cache | [ADR-022](../../decisions/ADR-022-consumer-application-context-bootstrap.md) · [bootstrap-and-cache.md](../app-context/bootstrap-and-cache.md) | **Required** validation item — AE is metadata/URL state; cache necessity is not assumed |
| Other discovered time-based caches | (add when found) | Same dispositions |

For each reviewed item capture:

| Field | |
| --- | --- |
| Scope owner | |
| Justification | |
| Problem being solved | |
| Current benefit | |
| Architecture alignment | |
| Disposition | **Retain** / **Reclassify** / **Refactor** / **Remove** |

Also validate ADR-020 classification wording (Working Data State vs Configuration Workspace State vs “cache”).

Validation runs **after documentation merge**, before Shared-UI / EAC / INV / QCR alignment reviews — [README.md](README.md) § Post-documentation review sequence.

New time-only caches proposed after ADR-033 still require explicit architectural justification and approval (deviation or ADR).
