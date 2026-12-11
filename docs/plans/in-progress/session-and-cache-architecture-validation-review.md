<!-- Classification: H; Scope: platform; Domain: Platform; Capability: SessionCache -->
# Session & Cache Architecture Validation Review

Owner: Architecture

**Status:** Dispositions decided (Architecture Authority). Code remediation is a **separate** Shared-UI / product alignment workstream — [architecture/session-and-cache/README.md](../../../architecture/session-and-cache/README.md) § Post-documentation review sequence.

**SSOT outcomes:** [cache-governance.md](../../../architecture/session-and-cache/cache-governance.md) § Architecture Validation Outcomes · [ADR-033](../../../decisions/ADR-033-session-and-cache-architecture.md).

**Mode of original review:** Validate pending ADR-020 / ADR-012 / ADR-014 / ADR-022 items under ADR-033. No code remediation in this change set.

Finding shape: [review-governance.md](../../review-governance.md).

---

## Finding 1 — ADR-020 Configuration Session classification

| Field | |
| --- | --- |
| **Problem** | `EacConfigurationSession` was titled/mapped as a “cache” and left pending Working Data vs Configuration Workspace State classification under ADR-033. |
| **Evidence** | [ADR-020](../../../decisions/ADR-020-configuration-session-cache.md); [configuration-session-cache.md](../../../architecture/app-configuration/configuration-session-cache.md); circuit-scoped baselines + dirty working copies; no TTL; event-driven rebuild. |
| **Recommended Action** | **RECLASSIFY** as **Working Data State** (Browser Tab). Do not invent a Configuration Workspace State category. Keep mechanics in App Configuration SSOT. Not a Topic 9 waiver. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No — Architecture Authority accepted Working Data State classification. |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | STANDARDS classify ADR-020 as Working Data State; “cache” is not the primary classification. |

---

## Finding 2 — ADR-012 Identity Gate TTL cache

| Field | |
| --- | --- |
| **Problem** | Process-local ~60s `IMemoryCache` in front of Identity Gate is time-based, outside closed storage list, and not architecturally required for mid-session enablement policy under ADR-033. |
| **Evidence** | [ADR-012](../../../decisions/ADR-012-cookie-session-management.md); `SqlIdentitySessionGate`; TTL-only invalidation; gate policy separable from cache. |
| **Recommended Action** | **REMOVE** the TTL cache. **Keep** Identity Gate policy. Approved successor: **Page Scope lifecycle-scoped gate result** (seed from Database at page entry; terminate on navigation; no process/Application-scope cache). |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No — Architecture Authority overrode query-every-evaluation; Page Scope successor approved. |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Docs record REMOVE + Page Scope target; Shared-UI alignment removes process TTL and implements Page Scope gate projection. |

---

## Finding 3 — ADR-014 Authorization Code TTL cache

| Field | |
| --- | --- |
| **Problem** | Process-local ~60s Authorization Code `IMemoryCache` is Application Scope time-based memoization, not required by Page Scope Authorization State or Page Initialization placement under ADR-033. |
| **Evidence** | [ADR-014](../../../decisions/ADR-014-platform-authorization.md); `SqlBoAuthorizationService.CacheTtl`; `InvalidateUser`; object-admin path already immediate SQL. |
| **Recommended Action** | **REMOVE** the TTL cache. **Keep** `IBoAuthorizationService` and Page Initialization evaluation. Approved successor: **Page Scope lifecycle-scoped authorization runtime state** (seed at Page Initialization from Database; terminate on navigation; no cross-tab retention; privileged writes re-query DB). |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No — Architecture Authority directed Page Scope as preferred successor. |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Docs record REMOVE + Page Scope target; Shared-UI alignment removes process TTL and implements Page Scope authz state. |

---

## Finding 4 — ADR-022 AE Bootstrap TTL cache

| Field | |
| --- | --- |
| **Problem** | Process absolute 60s `IMemoryCache` of `P_GET_EACApplicationAccessContext` facts is not implied by Application Context State (Browser Tab metadata / URL-derived). Effectively time-only (`Invalidate` unused). |
| **Evidence** | [ADR-022](../../../decisions/ADR-022-consumer-application-context-bootstrap.md); [bootstrap-and-cache.md](../../../architecture/app-context/bootstrap-and-cache.md); `SqlBoApplicationAccessBootstrap`. |
| **Recommended Action** | **REFACTOR** — keep bootstrap/resolution; replace process TTL cache with lifecycle-aligned Browser Tab / circuit-scoped snapshot (event-driven refresh); do not treat TTL cache as App Context architecture. |
| **Scope** | Documentation + Major Implementation |
| **Owner Decision Required?** | No — disposition accepted in validation. |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Docs record REFACTOR target; Shared-UI alignment removes absolute process TTL as architecture-required behavior. |

---

## Finding 5 — Related TTL inventory

| Field | |
| --- | --- |
| **Problem** | Confirm whether other in-scope time-based caches exist beside the three SHARED-UI ~60s caches. |
| **Evidence** | Cookie idle 8h / absolute 24h are auth-ticket policy (not TTL-cache backlog). EAC Configuration Session has no TTL. Object-admin GroupGUID checks are immediate SQL. |
| **Recommended Action** | No additional in-scope process TTL cache candidates. Cookie lifetimes remain ADR-012 ticket policy. |
| **Scope** | Documentation Only |
| **Owner Decision Required?** | No |
| **Reviewer Recommendation** | Implement |
| **Expected Outcome** | Validation inventory closed for this backlog set. |

---

## Executive Summary

### Implement Now

- Documentation: record Architecture Validation Outcomes (RECLASSIFY ADR-020; REMOVE ADR-012/014 caches; REFACTOR ADR-022 TTL cache; Page Scope successors for 012/014).
- Shared-UI / product alignment (separate workstream): implement REMOVE/REFACTOR targets.

### Future Validation

- None for this backlog set beyond the scheduled Shared-UI → EAC → INV/QCR alignment reviews.

### Owner Decision Required

- None remaining — Architecture Authority accepted Page Scope successors for ADR-012/014.

### Potentially Overstated / Recheck

- None.

### Recommended Disposition

**Close review and implement approved findings** (documentation in this STANDARDS change set; code remediation via Shared-UI alignment review next).
